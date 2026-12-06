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
    private let context: GameContext
    private let totalRounds: Int
    private let theme: String
    private var deck: [String] = []

    private(set) var currentRound = 1
    private(set) var currentWord = ""

    var isHost: Bool { context.isHost }

    init(
        context: GameContext,
        schedule: GameSchedule,
        initialState: MimicaRoundState? = nil
    ) {
        self.context = context
        self.totalRounds = schedule.rounds
        self.theme = schedule.theme

        if context.isHost {
            advanceToRound(1)
        } else if let initialState {
            apply(initialState)
        }
    }

    func apply(_ state: MimicaRoundState) {
        currentRound = state.round
        currentWord = state.words[context.localPlayer.id] ?? ""
    }

    func finishRound() {
        guard isHost else { return }

        if currentRound < totalRounds {
            advanceToRound(currentRound + 1)
        } else {
            context.onNextGame()
        }
    }

    private func advanceToRound(_ round: Int) {
        let words = Dictionary(
            uniqueKeysWithValues: context.allPlayers.map { ($0.id, nextWord()) }
        )
        let state = MimicaRoundState(round: round, words: words)
        apply(state)

        Task {
            if let data = try? JSONEncoder().encode(state) {
                try? await context.sendEvent(data)
            }
        }
    }

    private func nextWord() -> String {
        if deck.isEmpty {
            let primary = MimicaWordBank.wordsByTheme[theme] ?? []
            let others = MimicaWordBank.wordsByTheme
                .filter { $0.key != theme }
                .flatMap(\.value)
            deck = primary.shuffled() + others.shuffled()
        }
        return deck.removeFirst()
    }
}
