//
//  GameModule.swift
//  AHA
//
//  Created by Vitor Silva Souza on 02/12/26.
//

import Foundation

/// The identity and catalog metadata that a game exposes to the registry.
public protocol GameModule: Identifiable, Sendable {
    /// The game identifier used as the registry key.
    var id: GameID { get }
    /// The game name to display in the interface.
    var displayName: String { get }
    /// The icon name supplied by this module.
    var iconName: String { get }
    /// A short description for the game catalog.
    var summary: String { get }
}
