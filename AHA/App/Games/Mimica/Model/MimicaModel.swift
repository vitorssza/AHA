//
//  MimicaModel.swift
//  AHA
//
//  Created by Vitor Silva Souza on 05/12/26.
//

import Foundation

/// A charades round snapshot identifying the performer, the word to act out, its theme, and progress through the scheduled rounds.
public struct MimicaGameState: Codable, Equatable, Sendable {
    public var round: Int
    public var totalRounds: Int
    public var themeHint: String
    public var secretWord: String
    public var mimicPlayerID: UUID
}

/// A charades event carrying a state request, a round snapshot, or the performer’s request to finish.
public enum MimicaNetworkAction: Codable, Sendable {
    case syncState(MimicaGameState)
    case finishRound(senderID: UUID)
    case requestState
}

/// The tutorial steps for acting out a prompt and guessing it from gestures.
enum MimicaModel {
    static let tutorialSteps: [TutorialGames] = [
        TutorialGames(
            jogonome: "JOGO DA MIMÍCA",
            title: "Descubra\nsua palavra",
            description: "Veja a sua palavra. Não deixe que os outros jogadores descubram antes da hora!",
            image: "tutorialAsterisk"),
        
        TutorialGames(
            jogonome: "JOGO DA MIMÍCA",
            title: "Faça\na mímica",
            description: "Use gestos para dar pistas.\nAtenção: falar, escrever ou apontar objetos está proibido!",
            image:"tutorialHands"),
        
        TutorialGames(
            jogonome: "JOGO DA MIMÍCA",
            title: "Adivinhe\ne descubra",
            description: "Outros jogadores tentam descobrir, quem acertar ganha.",
            image:"tutorialDialogue"),
    ]
}
