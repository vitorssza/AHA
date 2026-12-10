//
//  MimicaViewModel.swift
//  AHA
//
//  Created by Vitor Silva Souza on 05/12/26.
//

import Foundation
import Observation

/// Coordinates the word and performer for each charades round.
///
/// The host cycles through unused performers and checks the sender of a finish request against the current performer.
@Observable
@MainActor
final class MimicaViewModel {
    private(set) var state: MimicaGameState?
    
    private(set) var players: [Player]
    let localPlayerID: UUID
    let isHost: Bool
    let totalRounds: Int
    let theme: WordTheme
    
    private var usedWords: Set<String> = []
    private var usedMimicIDs: Set<UUID> = []
    private let sendEvent: (@Sendable (Data) async throws -> Void)?
    private let onFinishGame: (() -> Void)?
    
    var currentRound: Int { state?.round ?? 1 }
    var isLastRound: Bool { currentRound >= totalRounds }
    var currentWord: String { state?.secretWord ?? "..." }
    var themeHint: String { state?.themeHint ?? theme.rawValue }
    
    var isLocalPlayerMimic: Bool {
        state?.mimicPlayerID == localPlayerID
    }
    
    var mimicPlayer: Player? {
        guard let mimicID = state?.mimicPlayerID else { return nil }
        return players.first { $0.id == mimicID }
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
    
    /// Refreshes the roster and redraws the current round on the host if the performer left and another player remains.
    func updatePlayers(_ newPlayers: [Player]) {
        self.players = newPlayers
        guard isHost, let currentMimicID = state?.mimicPlayerID else { return }
        if !newPlayers.isEmpty && !newPlayers.contains(where: { $0.id == currentMimicID }) {
            startNewRound(round: currentRound)
        }
    }
    
    /// Lets the current performer end the round directly as host or request advancement as a guest.
    func finishCurrentRound() {
        guard isLocalPlayerMimic else { return }
        if isHost {
            nextRoundOrFinish()
        } else {
            sendAction(.finishRound(senderID: localPlayerID))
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
    
    /// Applies a round snapshot or handles a host-side request.
    ///
    /// A finish request advances only when its sender matches the current performer.
    func handleReceivedEvent(_ data: Data) {
        guard let action = try? JSONDecoder().decode(MimicaNetworkAction.self, from: data) else { return }
        switch action {
        case .syncState(let newState):
            self.state = newState
        case .finishRound(let senderID):
            if isHost, senderID == state?.mimicPlayerID {
                nextRoundOrFinish()
            }
        case .requestState:
            if isHost, let state {
                sendAction(.syncState(state))
            }
        }
    }
    
    private func startNewRound(round: Int) {
        let entry = WordCatalog.randomEntry(for: theme, excluding: usedWords)
        usedWords.insert(entry.word)
        
        let mimicID = pickRandomMimicID()
        
        let newState = MimicaGameState(
            round: round,
            totalRounds: totalRounds,
            themeHint: entry.actualTheme.rawValue,
            secretWord: entry.word,
            mimicPlayerID: mimicID
        )
        
        self.state = newState
        sendAction(.syncState(newState))
    }
    
    private func pickRandomMimicID() -> UUID {
        var candidates = players.filter { !usedMimicIDs.contains($0.id) }
        
        if candidates.isEmpty {
            let lastMimicID = state?.mimicPlayerID
            usedMimicIDs.removeAll()
            candidates = players.count > 1
            ? players.filter { $0.id != lastMimicID }
            : players
        }
        
        let chosenID = candidates.randomElement()?.id ?? localPlayerID
        usedMimicIDs.insert(chosenID)
        return chosenID
    }
    
    private func sendAction(_ action: MimicaNetworkAction) {
        guard let sendEvent, let data = try? JSONEncoder().encode(action) else { return }
        Task {
            try? await sendEvent(data)
        }
    }
}
