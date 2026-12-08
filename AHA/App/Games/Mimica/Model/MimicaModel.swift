//
//  MimicaModel.swift
//  AHA
//
//  Created by Vitor Silva Souza on 05/12/26.
//

import Foundation

public struct MimicaGameState: Codable, Equatable, Sendable {
    public var round: Int
    public var totalRounds: Int
    public var themeHint: String
    public var secretWord: String
    public var mimicPlayerID: UUID
}

public enum MimicaNetworkAction: Codable, Sendable {
    case syncState(MimicaGameState)
    case finishRound(senderID: UUID)
    case requestState
}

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
            title: "Adivinhe e pontue",
            description: "Outros jogadores tentam descobrir antes que o tempo acabe. Se acertar ganha.",
            image:"dialogo"),
    ]
}
