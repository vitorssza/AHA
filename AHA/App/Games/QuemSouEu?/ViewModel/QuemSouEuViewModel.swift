//
//  QuemSouEuViewModel.swift
//  AHA
//
//  Created by Vitor Silva Souza on 05/12/26.
//

import Foundation
import Observation
import SwiftUI

@Observable
@MainActor
final class QuemSouEuViewModel {
    private(set) var state: QuemSouEuModel?
    var revealOwnWord: Bool = false

    private(set) var players: [Player]
    let localPlayerID: UUID
    let isHost: Bool
    let totalRounds: Int
    let theme: WordTheme

    private var usedWords: Set<String> = []
    private let sendEvent: (@Sendable (Data) async throws -> Void)?
    private let onFinishGame: (() -> Void)?

    var currentRound: Int { state?.round ?? 1 }
    var isLastRound: Bool { currentRound >= totalRounds }

    var cardItems: [WhoAmICardItem] {
        guard let state else { return [] }
        return players.map { player in
            let isMe = player.id == localPlayerID
            let isActive = player.id == state.activePlayerID
            return WhoAmICardItem(
                id: player.id,
                displayName: isMe ? "Você" : player.name,
                avatarSymbol: player.avatarSymbol,
                backgroundColor: player.assignedColor?.color ?? .gray,
                word: state.assignments[player.id] ?? "...",
                isWordHidden: isMe && !revealOwnWord,
                isHighlighted: isMe
            )
        }
    }

    init(
        players: [Player],
        localPlayerID: UUID,
        isHost: Bool,
        totalRounds: Int = 2,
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
    }

    func nextTurn() {
        guard isHost, var current = state, !current.turnOrder.isEmpty else { return }
        current.activeTurnIndex = (current.activeTurnIndex + 1) % current.turnOrder.count
        self.state = current
        broadcast(current)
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
        if let action = try? JSONDecoder().decode(QuemSouEuNetworkAction.self, from: data) {
            switch action {
            case .syncState(let decoded):
                self.state = decoded
            case .requestState:
                if isHost, let state {
                    broadcast(state)
                }
            }
            return
        }
        if let decoded = try? JSONDecoder().decode(QuemSouEuModel.self, from: data) {
            self.state = decoded
        }
    }

    private func startNewRound(round: Int) {
        var assignments: [UUID: String] = [:]
        for player in players {
            let word = WordCatalog.randomWord(for: theme, excluding: usedWords)
            usedWords.insert(word)
            assignments[player.id] = word
        }

        let newState = QuemSouEuModel(
            round: round,
            totalRounds: totalRounds,
            theme: theme,
            assignments: assignments,
            turnOrder: players.map(\.id).shuffled(),
            activeTurnIndex: 0
        )

        self.revealOwnWord = false
        self.state = newState
        broadcast(newState)
    }

    private func broadcast(_ gameState: QuemSouEuModel) {
        sendAction(.syncState(gameState))
    }

    private func sendAction(_ action: QuemSouEuNetworkAction) {
        guard let sendEvent, let data = try? JSONEncoder().encode(action) else { return }
        Task {
            try? await sendEvent(data)
        }
    }
}
