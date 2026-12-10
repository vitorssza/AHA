//
//  GameSchedule.swift
//  AHA
//
//  Created by Vitor Silva Souza on 02/12/26.
//

import Foundation

/// One slot in the host’s ordered schedule, including its game, round count, and word theme.
///
/// Its UUID identifies the slot across room updates.
public struct GameSchedule: Identifiable, Codable, Hashable, Sendable {
    /// The identity of this schedule slot, independent of which game it runs.
    public let id: UUID
    /// The game to run when this slot becomes active.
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
