//
//  ImpostorModel.swift
//  AHA
//
//  Created by Vitor Silva Souza on 05/12/26.
//

import Foundation

/// The shared snapshot of an Impostor round, including the secret, assigned roles, voting readiness, and each voter’s chosen target.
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

/// A game-event payload that requests the current round, synchronizes it, signals readiness, or submits a vote.
public enum ImpostorNetworkAction: Codable, Sendable {
    case syncState(ImpostorGameState)
    case requestVote(playerID: UUID)
    case submitVote(voterID: UUID, targetID: UUID)
    case requestState
}

/// The tutorial steps that introduce the secret word, discussion, and voting phases of Impostor.
enum ImpostorModel {
    static let tutorialSteps: [TutorialGames] = [
        TutorialGames(
            jogonome: "JOGO DO IMPOSTOR",
            title: "Veja a sua\npalavra",
            description: "Todos recebem a mesma\npalavra, menos o impostor, que\nnão sabe qual é.",
            image:"tutorialAsterisk"),
        
        TutorialGames(
            jogonome: "JOGO DO IMPOSTOR",
            title: "Dê pistas sem\nse entregar",
            description: "Na sua vez, faça uma pergunta que\nte ajude a identificar o impostor\nentre o grupo.",
            image:"tutorialPath"),
        
        TutorialGames(
            jogonome: "JOGO DO IMPOSTOR",
            title: "Conversem\ne votem",
            description: "Debatam as suspeitas e votem\nem quem parece ser o impostor.",
            image:"tutorialDialogue")
    ]
}
