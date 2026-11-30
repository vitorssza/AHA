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
        case setup
        case preparing
        case ready
        case waiting(String)
        case failed(String)
        case cancelled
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
            qos: .userInitiated
        )
    }
    
    public func start() {
        connection.stateUpdateHandler = { [weak self] newState in
            guard let self else { return }
            self.handleStateUpdate(newState)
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
        
        let framerMessage = NWProtocolFramer.Message(definition: PartyGameFramer.definition)
        let context = NWConnection.ContentContext(
            identifier: "PartyGameEnvelope",
            metadata: [framerMessage]
        )
        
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
            guard let self else { return }
            
            if let data = content, !data.isEmpty {
                do {
                    let envelope = try self.decoder.decode(NetworkEnvelope.self, from: data)
                    self.onMessageReceived?(self.id, envelope)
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
    
    private func handleStateUpdate(_ nwState: NWConnection.State) {
        switch nwState {
        case .setup:
            onStateChange?(id, .setup)
        case .preparing:
            onStateChange?(id, .preparing)
        case .ready:
            onStateChange?(id, .ready)
        case .waiting(let error):
            onStateChange?(id, .waiting(error.localizedDescription))
        case .failed(let error):
            onStateChange?(id, .failed(error.localizedDescription))
        case .cancelled:
            onStateChange?(id, .cancelled)
        @unknown default:
            break
        }
    }
}
