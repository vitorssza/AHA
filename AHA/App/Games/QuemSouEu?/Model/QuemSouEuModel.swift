//
//  QuemSouEuModel.swift
//  AHA
//
//  Created by Vitor Silva Souza on 05/12/26.
//

import Foundation

/// The synchronized Who Am I round, mapping players to secret identities and tracking the shuffled turn order and active position.
public struct QuemSouEuModel: Codable, Equatable, Sendable {
    public var round: Int
    public var totalRounds: Int
    public var theme: WordTheme
    public var assignments: [UUID: String]
    public var turnOrder: [UUID]
    public var activeTurnIndex: Int
    
    /// The player at the current position in the turn order, or nil if the index is invalid.
    public var activePlayerID: UUID? {
        guard turnOrder.indices.contains(activeTurnIndex) else { return nil }
        return turnOrder[activeTurnIndex]
    }
}

/// A request for the current Who Am I round or a snapshot containing its assignments and turn order.
public enum QuemSouEuNetworkAction: Codable, Sendable {
    case syncState(QuemSouEuModel)
    case requestState
}

/// The tutorial steps that introduce hidden identities, questions, and guesses in Who Am I.
enum QuemSouModel {
    static let tutorialSteps: [TutorialGames] = [
        TutorialGames(
            jogonome: "JOGO DO QUEM SOU EU?",
            title: "Descubra\nsua identidade",
            description: "Os outros jogadores recebem\nquem você é, mas você não.",
            image: "tutorialShield"),
        
        TutorialGames(
            jogonome: "JOGO DO QUEM SOU EU?",
            title: "Faça\nperguntas",
            description: "Na sua vez, faça uma pergunta que te ajude identificar quem você é.",
            image:"tutorialGuess"),
        
        TutorialGames(
            jogonome: "JOGO DO QUEM SOU EU?",
            title: "Arrisque\nseu palpite",
            description: "Quando achar que descobriu sua identidade, dê seu palpite! Se acertar, você vence a rodada.",
            image:"tutorialDialogue"),
    ]
}
