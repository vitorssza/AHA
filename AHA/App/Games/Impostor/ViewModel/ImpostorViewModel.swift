//
//  ImpostorViewModel.swift
//  AHA
//
//  Created by Vitor Silva Souza on 05/12/26.
//

import Foundation
import Observation

/// Coordinates secret roles, readiness, and ballots for an Impostor game.
///
/// The host chooses the word and roles and broadcasts each change. Guests derive their card from the shared snapshot and send their choices to the host.
@Observable
@MainActor
final class ImpostorViewModel {
    private(set) var state: ImpostorGameState?
    
    private(set) var players: [Player]
    let localPlayerID: UUID
    let isHost: Bool
    let totalRounds: Int
    let theme: WordTheme
    
    private var usedWords: Set<String> = []
    private let sendEvent: (@Sendable (Data) async throws -> Void)?
    private let onFinishGame: (() -> Void)?
    
    var cardState: SecretCardState {
        guard let state else { return .word("...") }
        return state.impostorPlayerID == localPlayerID
        ? .impostor(hint: state.themeHint)
        : .word(state.secretWord)
    }
    
    var currentRound: Int { state?.round ?? 1 }
    var isLastRound: Bool { currentRound >= totalRounds }
    
    var startingPlayerName: String {
        guard let id = state?.startingPlayerID,
              let player = players.first(where: { $0.id == id }) else {
            return "..."
        }
        return player.id == localPlayerID ? "Você" : player.name
    }
    
    init(
        players: [Player],
        localPlayerID: UUID,
        isHost: Bool,
        totalRounds: Int = 3,
        theme: WordTheme = .general,
        sendEvent: (@Sendable (Data) async throws -> Void)? = nil,
        onFinishGame: (() -> Void)? = nil
    ) {
        self.players = players
        self.localPlayerID = localPlayerID
        self.isHost = isHost
        self.totalRounds = totalRounds
        self.theme = theme
        self.sendEvent = sendEvent
        self.onFinishGame = onFinishGame
    }
    
    /// Starts the first round on the host and publishes its initial state.
    func startGame() {
        guard isHost else { return }
        startNewRound(round: 1)
    }
    
    /// Asks the host to resend its current round snapshot when called on a guest.
    func requestState() {
        guard !isHost else { return }
        sendAction(.requestState)
    }
    
    /// Requests the initial snapshot up to ten times at half-second intervals, stopping when state arrives or the task is cancelled.
    func requestStateWhileNil() async {
        guard !isHost else { return }
        for _ in 0..<60 {
            guard state == nil, !Task.isCancelled else { return }
            sendAction(.requestState)
            try? await Task.sleep(for: .milliseconds(500))
        }
    }
    
    /// Prunes readiness and ballots involving departed players on the host and rechecks whether voting can open.
    func updatePlayers(_ newPlayers: [Player]) {
        self.players = newPlayers
        guard isHost, var current = state else { return }
        let activeIDs = Set(newPlayers.map(\.id))
        current.readyToVoteIDs = current.readyToVoteIDs.intersection(activeIDs)
        current.votes = current.votes.filter { activeIDs.contains($0.key) && activeIDs.contains($0.value) }
        if !newPlayers.isEmpty, current.readyToVoteIDs.count >= newPlayers.count {
            current.isVotingOpen = true
        }
        self.state = current
        sendAction(.syncState(current))
    }
    
    /// Marks the local player ready to vote, forwarding the request to the host when playing as a guest.
    func requestVote() {
        if isHost {
            applyRequestVote(playerID: localPlayerID)
        } else {
            sendAction(.requestVote(playerID: localPlayerID))
        }
    }
    
    /// Submits the local player’s choice of suspect to the host for inclusion in the round snapshot.
    func submitVote(targetID: UUID) {
        if isHost {
            applyVote(voterID: localPlayerID, targetID: targetID)
        } else {
            sendAction(.submitVote(voterID: localPlayerID, targetID: targetID))
        }
    }
    
    /// Starts the next round on the host or invokes the game completion callback after the final round.
    func nextRoundOrFinish() {
        guard isHost else { return }
        if isLastRound {
            onFinishGame?()
        } else {
            startNewRound(round: currentRound + 1)
        }
    }
    
    /// Applies a round snapshot or, on the host, processes a state request, readiness signal, or ballot.
    func handleReceivedEvent(_ data: Data) {
        guard let action = try? JSONDecoder().decode(ImpostorNetworkAction.self, from: data) else { return }
        switch action {
        case .syncState(let newState):
            self.state = newState
        case .requestVote(let playerID):
            if isHost { applyRequestVote(playerID: playerID) }
        case .submitVote(let voterID, let targetID):
            if isHost { applyVote(voterID: voterID, targetID: targetID) }
        case .requestState:
            if isHost, let state {
                sendAction(.syncState(state))
            }
        }
    }
    
    private func startNewRound(round: Int) {
        let entry = WordCatalog.randomEntry(for: theme, excluding: usedWords)
        usedWords.insert(entry.word)
        
        let impostorID = players.randomElement()?.id ?? localPlayerID
        let starterID = players.randomElement()?.id ?? localPlayerID
        
        let newState = ImpostorGameState(
            round: round,
            totalRounds: totalRounds,
            themeHint: entry.actualTheme.rawValue,
            secretWord: entry.word,
            impostorPlayerID: impostorID,
            startingPlayerID: starterID
        )
        
        self.state = newState
        sendAction(.syncState(newState))
    }
    
    private func applyRequestVote(playerID: UUID) {
        guard var current = state else { return }
        current.readyToVoteIDs.insert(playerID)
        if current.readyToVoteIDs.count >= players.count {
            current.isVotingOpen = true
        }
        self.state = current
        sendAction(.syncState(current))
    }
    
    private func applyVote(voterID: UUID, targetID: UUID) {
        guard var current = state else { return }
        current.votes[voterID] = targetID
        self.state = current
        sendAction(.syncState(current))
    }
    
    private func sendAction(_ action: ImpostorNetworkAction) {
        guard let sendEvent, let data = try? JSONEncoder().encode(action) else { return }
        Task {
            try? await sendEvent(data)
        }
    }
}
