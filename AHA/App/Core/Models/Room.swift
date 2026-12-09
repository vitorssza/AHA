//
//  Room.swift
//  AHA
//
//  Created by Pedro Henrique Hossaka Teruel on 30/11/26.
//

import Foundation

/// The shared snapshot of a multiplayer room, including its roster, schedule, session phase,
/// and temporarily disconnected players.
public struct Room: Codable, Hashable, Sendable {
    public var roomName: String
    public var players: [Player]
    public var schedule: [GameSchedule]
    public var phase: SessionPhase
    /// Players retained in the roster during the host’s disconnect grace period.
    public var disconnectedPlayerIDs: Set<UUID> = []
    
    public init(
        roomName: String,
        players: [Player] = [],
        schedule: [GameSchedule] = [],
        phase: SessionPhase = .lobby,
        disconnectedPlayerIDs: Set<UUID> = []
    ) {
        self.roomName = roomName
        self.players = players
        self.schedule = schedule
        self.phase = phase
        self.disconnectedPlayerIDs = disconnectedPlayerIDs
    }
    
    /// The scheduled entry at the active index, or nil in the lobby, after completion, or when the
    /// index is out of bounds.
    public var currentGame: GameSchedule? {
        guard case .playing(let index) = phase,
              schedule.indices.contains(index) else {
            return nil
        }
        return schedule[index]
    }
}

