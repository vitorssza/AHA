//
//  ImpostorModel.swift
//  AHA
//
//  Created by Vitor Silva Souza on 05/12/26.
//

import Foundation

public struct ImpostorGameState: Codable, Equatable, Sendable {
    public var round: Int
    public var totalRounds: Int
    public var themeHint: String
    public var secretWord: String
    public var impostorPlayerID: UUID
    public var startingPlayerID: UUID
    public var readyToVoteIDs: Set<UUID> = []
    public var isVotingOpen: Bool = false
    public var votes: [UUID: UUID] = [:]
}

public enum ImpostorNetworkAction: Codable, Sendable {
    case syncState(ImpostorGameState)
    case requestVote(playerID: UUID)
    case submitVote(voterID: UUID, targetID: UUID)
    case requestState
}

enum ImpostorModel {
    static let tutorialSteps: [TutorialGames] = [
        TutorialGames(
            jogonome: "JOGO DO IMPOSTOR",
            title: "Veja a sua palavra",
            description: "Todos recebem a mesma palavra, menos o impostor, que não sabe qual é.",
            image:"codigo"),
           
        TutorialGames(
            jogonome: "JOGO DO IMPOSTOR",
            title: "Dê pistas sem se entregar",
            description: "Na sua vez, faça uma pergunta que te ajude identificar o impostor entre o grupo.",
            image:"caminho"),
        
        TutorialGames(
            jogonome: "JOGO DO IMPOSTOR",
            title: "Conversem e votem",
            description: "Debatam as suspeitas e votem em quem parece ser o impostor.",
            image:"dialogo")
    ]
}
