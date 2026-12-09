//
//  MimicaViewModel.swift
//  AHA
//
//  Created by Vitor Silva Souza on 05/12/26.
//

import Foundation
import Observation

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
        guard isHost, let currentMimicID = state?.mimicPlayerID else { return }
        if !newPlayers.isEmpty && !newPlayers.contains(where: { $0.id == currentMimicID }) {
            startNewRound(round: currentRound)
        }
    }

    func finishCurrentRound() {
        guard isLocalPlayerMimic else { return }
        if isHost {
            nextRoundOrFinish()
        } else {
            sendAction(.finishRound(senderID: localPlayerID))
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
