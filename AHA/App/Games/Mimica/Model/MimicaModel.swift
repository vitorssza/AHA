//
//  MimicaModel.swift
//  AHA
//
//  Created by Vitor Silva Souza on 05/12/26.
//

import Foundation

/// A charades round snapshot identifying the performer, the word to act out, its theme, and
/// progress through the scheduled rounds.
public struct MimicaGameState: Codable, Equatable, Sendable {
    public var round: Int
    public var totalRounds: Int
    public var themeHint: String
    public var secretWord: String
    public var mimicPlayerID: UUID
}

/// A charades event carrying a state request, a round snapshot, or the performer’s request to
/// finish.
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
            title: "Descubra sua palavra",
            description: "Veja a sua palavra. Não deixe os outros jogadores descubram antes da hora!",
            image: "codigo"),
        
        TutorialGames(
            jogonome: "JOGO DA MIMÍCA",
            title: "Faça a mímica",
            description: "Use gestos para dar pistas. Atenção: falar, escrever ou apontar objetos está proibido!",
            image:"mimica"),
        
        TutorialGames(
            jogonome: "JOGO DA MIMÍCA",
            title: "Adivinhe e descubra",
            description: "Outros jogadores tentam descobrir, quem acertar ganha.",
            image:"dialogo"),
    ]
}
