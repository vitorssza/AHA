//
//  HostNetworkService.swift
//  AHA
//
//  Created by Vitor Silva Souza on 30/11/26.
//

import Foundation
import Network

public enum NetworkServiceError: LocalizedError, Sendable {
    case peerNotFound
    case notConnectedToHost
    
    public var errorDescription: String? {
        switch self {
        case .peerNotFound:
            return "Jogador não encontrado nas conexões ativas."
        case .notConnectedToHost:
            return "Não há conexão ativa com o Host."
        }
    }
}

@MainActor
public final class HostNetworkService {
    public private(set) var isHosting: Bool = false
    public private(set) var connectedPeerIDs: [UUID] = []
    
    private var listener: NWListener?
    private var connections: [UUID: PeerConnection] = [:]
    private let listenerQueue = DispatchQueue(
        label: "com.partygame.network.host.listener",
        qos: .userInitiated
    )
    
    public var onHostingStateChanged: ((Bool) -> Void)?
    public var onPeerConnected: ((UUID) -> Void)?
    public var onPeerDisconnected: ((UUID) -> Void)?
    public var onMessageReceived: ((UUID, NetworkEnvelope) -> Void)?
    public var onError: ((String) -> Void)?
    
    public init() {}
    
    public func startHosting(roomName: String) throws {
        stopHosting()
        
        let parameters = NetworkConfiguration.makeParameters()
        let newListener = try NWListener(using: parameters)
        
        newListener.service = NWListener.Service(
            name: roomName,
            type: NetworkConfiguration.bonjourServiceType,
            domain: NetworkConfiguration.bonjourDomain
        )
        
        newListener.stateUpdateHandler = { [weak self] newState in
            Task { @MainActor [weak self] in
                self?.handleListenerState(newState)
            }
        }
        
        newListener.newConnectionHandler = { [weak self] nwConnection in
            Task { @MainActor [weak self] in
                self?.acceptConnection(nwConnection)
            }
        }
        
        self.listener = newListener
        newListener.start(queue: listenerQueue)
    }
    
    public func stopHosting() {
        for peer in connections.values {
            peer.cancel()
        }
        connections.removeAll()
        connectedPeerIDs.removeAll()
        
        listener?.stateUpdateHandler = nil
        listener?.newConnectionHandler = nil
        listener?.cancel()
        listener = nil
        
        if isHosting {
            isHosting = false
            onHostingStateChanged?(false)
        }
    }
    
    public func send(_ envelope: NetworkEnvelope, to peerID: UUID) async throws {
        guard let peer = connections[peerID] else {
            throw NetworkServiceError.peerNotFound
        }
        try await peer.send(envelope)
    }
    
    public func broadcast(_ envelope: NetworkEnvelope, excluding excludedPeerID: UUID? = nil) async {
        let targets = connections.filter { $0.key != excludedPeerID }.map(\.value)
        
        await withTaskGroup(of: Void.self) { group in
            for peer in targets {
                group.addTask {
                    try? await peer.send(envelope)
                }
            }
        }
    }
    
    public func disconnectPeer(_ peerID: UUID) {
        guard let peer = connections.removeValue(forKey: peerID) else { return }
        peer.cancel()
        connectedPeerIDs.removeAll { $0 == peerID }
        onPeerDisconnected?(peerID)
    }
    
    private func handleListenerState(_ state: NWListener.State) {
        switch state {
        case .ready:
            isHosting = true
            onHostingStateChanged?(true)
        case .failed(let error):
            isHosting = false
            onHostingStateChanged?(false)
            onError?("Falha ao hospedar sala: \(error.localizedDescription)")
            stopHosting()
        case .cancelled:
            isHosting = false
            onHostingStateChanged?(false)
        default:
            break
        }
    }
    
    private func acceptConnection(_ nwConnection: NWConnection) {
        let peer = PeerConnection(connection: nwConnection)
        let peerID = peer.id
        
        peer.onStateChange = { [weak self] id, state in
            Task { @MainActor [weak self] in
                self?.handlePeerStateChange(peerID: id, state: state)
            }
        }
        
        peer.onMessageReceived = { [weak self] id, envelope in
            Task { @MainActor [weak self] in
                self?.onMessageReceived?(id, envelope)
            }
        }
        
        connections[peerID] = peer
        peer.start()
    }
    
    private func handlePeerStateChange(peerID: UUID, state: PeerConnection.State) {
        switch state {
        case .ready:
            if !connectedPeerIDs.contains(peerID) {
                connectedPeerIDs.append(peerID)
                onPeerConnected?(peerID)
            }
        case .failed, .cancelled:
            if connections.removeValue(forKey: peerID) != nil {
                connectedPeerIDs.removeAll { $0 == peerID }
                onPeerDisconnected?(peerID)
            }
        default:
            break
        }
    }
}
