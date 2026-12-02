//
//  GameRegistry.swift
//  AHA
//
//  Created by Vitor Silva Souza on 02/12/26.
//

import Foundation

@MainActor
public final class GameRegistry {
    public static let shared = GameRegistry()
    private var modules: [GameID: any GameModule] = [:]
    
    private init() {}
    
    public func register(_ module: any GameModule) {
        modules[module.id] = module
    }
    
    public func module(for id: GameID) -> (any GameModule)? {
        modules[id]
    }
    
    public var avaiableGames: [any GameModule] {
        GameID.allCases.compactMap { modules[$0] }
    }
}
