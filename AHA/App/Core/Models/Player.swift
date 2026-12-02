//
//  Player.swift
//  AHA
//
//  Created by Pedro Henrique Hossaka Teruel on 30/11/26.
//

import Foundation

public struct Player: Identifiable, Codable, Hashable, Sendable {
    public let id: UUID
    public var name: String
    public var avatarSymbol: String
    public var isHost: Bool

    public init(
        id: UUID = UUID(),
        name: String,
        avatarSymbol: String,
        isHost: Bool = false
    ) {
        self.id = id
        self.name = name
        self.avatarSymbol = avatarSymbol
        self.isHost = isHost
    }
}
