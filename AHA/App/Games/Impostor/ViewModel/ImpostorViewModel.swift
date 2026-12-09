//
//  ImpostorViewModel.swift
//  AHA
//
//  Created by Vitor Silva Souza on 05/12/26.
//

import Foundation
import Observation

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

    func startGame() {
        guard isHost else { return }
        startNewRound(round: 1)
    }

    func requestState() {
        guard !isHost else { return }
        sendAction(.requestState)
    }

    func requestStateWhileNil() async {
        guard !isHost else { return }
        for _ in 0..<10 {
            guard state == nil, !Task.isCancelled else { return }
            sendAction(.requestState)
            try? await Task.sleep(for: .milliseconds(500))
        }
    }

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

    func requestVote() {
        if isHost {
            applyRequestVote(playerID: localPlayerID)
        } else {
            sendAction(.requestVote(playerID: localPlayerID))
        }
    }

    func submitVote(targetID: UUID) {
        if isHost {
            applyVote(voterID: localPlayerID, targetID: targetID)
        } else {
            sendAction(.submitVote(voterID: localPlayerID, targetID: targetID))
        }
    }

    func nextRoundOrFinish() {
        guard isHost else { return }
        if isLastRound {
            onFinishGame?()
        } else {
            startNewRound(round: currentRound + 1)
        }
    }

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
