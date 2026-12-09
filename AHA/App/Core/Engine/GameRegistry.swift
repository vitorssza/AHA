//
//  GameRegistry.swift
//  AHA
//
//  Created by Vitor Silva Souza on 02/12/26.
//

import Foundation

/// A main-actor lookup table for game modules keyed by game identifier.
///
/// Registering a second module with the same identifier replaces the first.
@MainActor
public final class GameRegistry {
    public static let shared = GameRegistry()
    private var modules: [GameID: any GameModule] = [:]
    
    private init() {}
    
    /// Stores a game module, replacing the entry with the same game ID if one exists.
    public func register(_ module: any GameModule) {
        modules[module.id] = module
    }
    
    /// Returns the registered module for the given game ID, or nil if the registry has no entry.
    public func module(for id: GameID) -> (any GameModule)? {
        modules[id]
    }
    
    /// Registered modules in GameID declaration order, skipping identifiers with no registered
    /// module.
    public var avaiableGames: [any GameModule] {
        GameID.allCases.compactMap { modules[$0] }
    }
}
