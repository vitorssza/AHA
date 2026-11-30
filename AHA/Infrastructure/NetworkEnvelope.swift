//
//  NetworkEnvelope.swift
//  AHA
//
//  Created by Vitor Silva Souza on 30/11/26.
//

import Foundation

public nonisolated struct NetworkEnvelope: Codable, Sendable, Identifiable {
    public enum MessageKind: String, Codable, Sendable {
        case joinRequest       //convidado envia nome e avatar ao entrar
        case roomSnapshot      //host envia lista atualizada de jogadores e cronograma
        case scheduleUpdated   //host altera ordem ou regras dos jogos no lobby
        case sessionStarted    //host inicia a partida e navega todos para o primeiro jogo
        case gameEvent         //eventos internos do minigame ativo
        case nextGame          //host avança para o próximo jogo do cronograma
        case sessionEnded      //host encerra a sessão para todos
        case playerLeft        //notificação de saída de um jogador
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
        let data = try encoder.encode(content)
        return NetworkEnvelope(senderID: senderID, kind: kind, payload: data)
    }
    
    public func decode<T: Decodable>(
        _ type: T.Type,
        decoder: JSONDecoder = JSONDecoder()
    ) throws -> T {
        return try decoder.decode(type, from: payload)
    }
}
