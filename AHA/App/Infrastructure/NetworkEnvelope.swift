//
//  NetworkEnvelope.swift
//  AHA
//
//  Created by Vitor Silva Souza on 30/11/26.
//

import Foundation

/// The outer message exchanged by peers.
///
/// Its kind determines how to interpret the payload, while its ID, sender, and timestamp
/// describe the transmission.
public nonisolated struct NetworkEnvelope: Codable, Sendable, Identifiable {
    /// The room or game operation carried by an envelope, used by the recipient to select a payload
    /// handler.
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
    
    /// Encodes a structured value into the payload of a new envelope using the supplied JSON
    /// encoder.
    public static func make<T: Encodable>(
        senderID: UUID,
        kind: MessageKind,
        content: T,
        encoder: JSONEncoder = JSONEncoder()
    ) throws -> NetworkEnvelope {
        NetworkEnvelope(senderID: senderID, kind: kind, payload: try encoder.encode(content))
    }
    
    /// Decodes the payload as the requested type.
    ///
    /// Throws if the payload does not match that type.
    public func decode<T: Decodable>(
        _ type: T.Type,
        decoder: JSONDecoder = JSONDecoder()) throws -> T {
            try decoder.decode(type, from: payload)
        }
}
