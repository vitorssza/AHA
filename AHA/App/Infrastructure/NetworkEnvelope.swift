//
//  NetworkEnvelope.swift
//  AHA
//
//  Created by Vitor Silva Souza on 30/11/26.
//

import Foundation

public nonisolated struct NetworkEnvelope: Codable, Sendable, Identifiable {
    public enum MessageKind: String, Codable, Sendable {
        case joinRequest, roomSnapshot, scheduleUpdated, sessionStarted
        case gameEvent, nextGame, sessionEnded, playerLeft
    }
    
    public let id: UUID
    public let senderID: UUID
    public let timestamp: Date
    public let kind: MessageKind
    public let payload: Data
    
    public init(
        id: UUID = UUID(),
        senderID: UUID,
        timestamp: Date = Date(),
        kind: MessageKind,
        payload: Data = Data()
    ) {
        self.id = id
        self.senderID = senderID
        self.timestamp = timestamp
        self.kind = kind
        self.payload = payload
    }
    
    public static func make<T: Encodable>(
        senderID: UUID,
        kind: MessageKind,
        content: T,
        encoder: JSONEncoder = JSONEncoder()
    ) throws -> NetworkEnvelope {
        NetworkEnvelope(senderID: senderID, kind: kind, payload: try encoder.encode(content))
    }
    
    public func decode<T: Decodable>(
        _ type: T.Type,
        decoder: JSONDecoder = JSONDecoder()) throws -> T {
            try decoder.decode(type, from: payload)
        }
}
