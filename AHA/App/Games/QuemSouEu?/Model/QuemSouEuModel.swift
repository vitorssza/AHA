//
//  QuemSouEuModel.swift
//  AHA
//
//  Created by Vitor Silva Souza on 05/12/26.
//

import Foundation

public struct QuemSouEuModel: Codable, Equatable, Sendable {
    public var round: Int
    public var totalRounds: Int
    public var theme: WordTheme
    public var assignments: [UUID: String]
    public var turnOrder: [UUID]
    public var activeTurnIndex: Int

    public var activePlayerID: UUID? {
        guard turnOrder.indices.contains(activeTurnIndex) else { return nil }
        return turnOrder[activeTurnIndex]
    }
}

public enum QuemSouEuNetworkAction: Codable, Sendable {
    case syncState(QuemSouEuModel)
    case requestState
}

enum QuemSouModel {
    static let tutorialSteps: [TutorialGames] = [
        TutorialGames(
            jogonome: "JOGO DO QUEM SOU EU?",
            title: "Descubra sua identidade",
            description: "Os outros jogadores recebem quem você é, mas você não.",
            image: "quemsou"),
        
        TutorialGames(
            jogonome: "JOGO DO QUEM SOU EU?",
            title: "Faça perguntas",
            description: "Na sua vez, faça uma pergunta que te ajude identificar quem você é.",
            image:"adivinha"),
        
        TutorialGames(
            jogonome: "JOGO DO QUEM SOU EU?",
            title: "Arrisque seu palpite",
            description: "Quando achar que descobriu sua identidade, dê seu palpite! Se acertar, você\nvence a rodada.",
            image:"dialogo"),
    ]
}
