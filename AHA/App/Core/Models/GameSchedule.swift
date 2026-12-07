//
//  GameSchedule.swift
//  AHA
//
//  Created by Vitor Silva Souza on 02/12/26.
//

import Foundation

public struct GameSchedule: Identifiable, Codable, Hashable, Sendable {
    public let id: UUID
    public let idGame: GameID
    public var title: String
    public var rounds: Int
    public var theme: String
    
    public init(
    id: UUID = UUID(),
    idGame: GameID,
    title: String? = nil,
    rounds: Int = 1,
    theme: String = "Geral"
    ) {
        self.id = id
        self.idGame = idGame
        self.title = title ?? idGame.rawValue
        self.rounds = rounds
        self.theme = theme
    }
}
