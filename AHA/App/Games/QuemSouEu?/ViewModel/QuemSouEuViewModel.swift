//
//  QuemSouEuViewModel.swift
//  AHA
//
//  Created by Vitor Silva Souza on 05/12/26.
//

import Foundation
import Observation
import SwiftUI

/// Deals words to players on the host and derives identity cards for each device.
///
/// A local reveal flag controls whether the player sees their own assignment.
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
    
    /// Updates the roster used to display cards and assigns a word to any returning/new player missing one.
    func updatePlayers(_ newPlayers: [Player]) {
        self.players = newPlayers
        guard isHost, var current = state else { return }
        var changed = false
        for player in newPlayers where current.assignments[player.id] == nil {
            let word = WordCatalog.randomWord(for: theme, excluding: usedWords)
            usedWords.insert(word)
            current.assignments[player.id] = word
            changed = true
        }
        if changed {
            self.state = current
            broadcast(current)
        }
    }
    
    /// Moves the host’s active turn forward, wraps at the end of the turn order, and broadcasts the updated round.
    func nextTurn() {
        guard isHost, var current = state, !current.turnOrder.isEmpty else { return }
        current.activeTurnIndex = (current.activeTurnIndex + 1) % current.turnOrder.count
        self.state = current
        broadcast(current)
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
    
    /// Processes a state request or snapshot, also accepting a directly encoded round model from the earlier message format.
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
