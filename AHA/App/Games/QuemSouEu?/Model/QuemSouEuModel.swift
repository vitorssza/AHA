//
//  QuemSouEuModel.swift
//  AHA
//
//  Created by Vitor Silva Souza on 05/12/26.
//

import Foundation

public struct QuemSouEuModel: Codable, Equatable, Sendable {
    public var round: Int
    public var totalRounds: Int
    public var theme: WordTheme
    public var assignments: [UUID: String]
    public var turnOrder: [UUID]
    public var activeTurnIndex: Int

    public var activePlayerID: UUID? {
        guard turnOrder.indices.contains(activeTurnIndex) else { return nil }
        return turnOrder[activeTurnIndex]
    }
}
