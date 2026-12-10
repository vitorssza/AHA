//
//  GameContext.swift
//  AHA
//
//  Created by Vitor Silva Souza on 02/12/26.
//

import Foundation

/// The players, local role, and session callbacks available to a game.
///
/// Sending an event can throw, and advancing the schedule runs on the main actor.
public struct GameContext: Sendable {
    public let localPlayer: Player
    public let allPlayers: [Player]
    public let isHost: Bool
    /// Sends encoded game data through the session’s event transport.
    public let sendEvent: @Sendable (Data) async throws -> Void
    /// Advances the session schedule on the main actor.
    public let onNextGame: @MainActor @Sendable () -> Void
    
    public init(
        localPlayer: Player,
        allPlayers: [Player],
        isHost: Bool,
        sendEvent: @escaping @Sendable (Data) async throws -> Void,
        onNextGame: @escaping @MainActor @Sendable () -> Void
    ) {
        self.localPlayer = localPlayer
        self.allPlayers = allPlayers
        self.isHost = isHost
        self.sendEvent = sendEvent
        self.onNextGame = onNextGame
    }
}
