//
//  GameModule.swift
//  AHA
//
//  Created by Vitor Silva Souza on 02/12/26.
//

import Foundation

public protocol GameModule: Identifiable, Sendable {
    var id: GameID { get }
    var displayName: String { get }
    var iconName: String { get }
    var summary: String { get }
}
