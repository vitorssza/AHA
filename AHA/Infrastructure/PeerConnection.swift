//
//  PeerConnection.swift
//  AHA
//
//  Created by Vitor Silva Souza on 30/11/26.
//

import Foundation
import Network

public nonisolated final class PeerConnection: @unchecked Sendable, Identifiable {
    public enum State: Sendable, Equatable {
        case setup, preparing, ready, waiting(String), failed(String), cancelled
        
        init?(_ nwState: NWConnection.State) {
            switch nwState {
            case .setup: self = .setup
            case .preparing: self = .preparing
            case .ready: self = .ready
            case .waiting(let error): self = .waiting(error.localizedDescription)
            case .failed(let error): self = .failed(error.localizedDescription)
            case .cancelled: self = .cancelled
            @unknown default: return nil
            }
        }
    }
    
    public let id: UUID
    private let connection: NWConnection
    private let queue: DispatchQueue
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    
    public var onStateChange: (@Sendable (UUID, State) -> Void)?
    public var onMessageReceived: (@Sendable (UUID, NetworkEnvelope) -> Void)?
    
    public init(id: UUID = UUID(), connection: NWConnection) {
        self.id = id
        self.connection = connection
        self.queue = DispatchQueue(
            label: "com.partygame.network.connection.\(id.uuidString)",
            qos: .userInitiated)
    }
    
    public func start() {
        connection.stateUpdateHandler = { [weak self] newState in
            guard let self, let state = State(newState) else {
                return
            }
            self.onStateChange?(self.id, state)
        }
        receiveNextMessage()
        connection.start(queue: queue)
    }
    
    public func cancel() {
        onStateChange = nil
        onMessageReceived = nil
        connection.stateUpdateHandler = nil
        connection.cancel()
    }
    
    public func send(_ envelope: NetworkEnvelope) async throws {
        let data = try encoder.encode(envelope)
        let message = NWProtocolFramer.Message(definition: PartyGameFramer.definition)
        let context = NWConnection.ContentContext(identifier: "PartyGameEnvelope", metadata: [message])
        
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            connection.send(
                content: data,
                contentContext: context,
                isComplete: true,
                completion: .contentProcessed { error in
                    if let error {
                        continuation.resume(throwing: error)
                    } else {
                        continuation.resume()
                    }
                }
            )
        }
    }
    
    private func receiveNextMessage() {
        connection.receiveMessage { [weak self] content, _, _, error in
            guard let self else {
                return
            }
            
            if let data = content, !data.isEmpty {
                do {
                    self.onMessageReceived?(self.id, try self.decoder.decode(NetworkEnvelope.self, from: data))
                } catch {
                    self.onStateChange?(self.id, .failed("Erro ao decodificar mensagem: \(error.localizedDescription)"))
                }
            }
            
            if let error {
                self.onStateChange?(self.id, .failed(error.localizedDescription))
                return
            }
            
            if self.connection.state != .cancelled {
                self.receiveNextMessage()
            }
        }
    }
}
