//
//  GameContext.swift
//  AHA
//
//  Created by Vitor Silva Souza on 02/12/26.
//

import Foundation

public struct GameContext: Sendable {
    public let localPlayer: Player
    public let allPlayers: [Player]
    public let isHost: Bool
    public let sendEvent: @Sendable (Data) async throws -> Void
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
