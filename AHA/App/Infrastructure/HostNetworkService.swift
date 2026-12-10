//
//  HostNetworkService.swift
//  AHA
//
//  Created by Vitor Silva Souza on 30/11/26.
//

import Foundation
import Network

/// A send failure caused by a missing host connection or an unknown peer ID.
public enum NetworkServiceError: LocalizedError, Sendable {
    case peerNotFound, notConnectedToHost
    
    public var errorDescription: String? {
        switch self {
        case .peerNotFound:
            return "Jogador não encontrado nas conexões ativas."
        case .notConnectedToHost:
            return "Não há conexão ativa com o Host."
        }
    }
}

/// Advertises a Bonjour room, accepts incoming peers, and delivers envelopes to one or more connections.
///
/// Connection UUIDs identify sockets independently of player identities.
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
    
    /// Starts a listener and advertises the room with optional host avatar and color metadata.
    public func startHosting(
        roomName: String,
        hostIconRaw: String? = nil,
        hostColorRaw: String? = nil
    ) throws {
        stopHosting()
        let newListener = try NWListener(using: NetworkConfiguration.makeParameters())
        
        var txtRecord = NWTXTRecord()
        if let hostIconRaw { txtRecord["icon"] = hostIconRaw }
        if let hostColorRaw { txtRecord["color"] = hostColorRaw }
        
        newListener.service = NWListener.Service(
            name: roomName,
            type: NetworkConfiguration.bonjourServiceType,
            domain: NetworkConfiguration.bonjourDomain,
            txtRecord: txtRecord
        )
        newListener.stateUpdateHandler = { [weak self] state in
            Task { @MainActor [weak self] in
                self?.handleListenerState(state)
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
    
    /// Cancels peer connections and the listener, then updates the hosting state.
    public func stopHosting() {
        connections.values.forEach {
            $0.cancel()
        }
        connections.removeAll()
        listener?.stateUpdateHandler = nil
        listener?.newConnectionHandler = nil
        listener?.cancel()
        listener = nil
        
        if isHosting {
            setHosting(false)
        }
    }
    
    /// Sends to one peer.
    ///
    /// Throws if the peer ID is unknown or the transport fails.
    public func send(_ envelope: NetworkEnvelope, to peerID: UUID) async throws {
        guard let peer = connections[peerID] else {
            throw NetworkServiceError.peerNotFound
        }
        try await peer.send(envelope)
    }
    
    /// Sends concurrently to all connections except the optional excluded peer.
    ///
    /// Individual send failures are ignored.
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
    
    /// Closes the peer’s socket and reports the removal to the room owner.
    public func disconnectPeer(_ peerID: UUID) {
        removePeer(peerID, cancelSocket: true)
    }
    
    private func setHosting(_ value: Bool) {
        isHosting = value
        onHostingStateChanged?(value)
    }
    
    private func removePeer(_ peerID: UUID, cancelSocket: Bool) {
        guard let peer = connections.removeValue(forKey: peerID) else { return }
        if cancelSocket { peer.cancel() }
        connectedPeerIDs.removeAll() { $0 == peerID }
        onPeerDisconnected?(peerID)
    }
    
    private func handleListenerState(_ state: NWListener.State) {
        switch state {
        case .ready:
            setHosting(true)
        case .failed(let error):
            setHosting(false)
            onError?("Falha ao hospedar sala: \(error.localizedDescription)")
            stopHosting()
        case .cancelled:
            setHosting(false)
        default:
            break
        }
    }
    
    private func acceptConnection(_ nwConnection: NWConnection) {
        let peer = PeerConnection(connection: nwConnection)
        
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
        connections[peer.id] = peer
        peer.start()
    }
    
    private func handlePeerStateChange(peerID: UUID, state: PeerConnection.State) {
        
        switch state {
        case .ready where !connectedPeerIDs.contains(peerID):
            connectedPeerIDs.append(peerID)
            onPeerConnected?(peerID)
            
        case .failed, .cancelled:
            removePeer(peerID, cancelSocket: false)
        default:
            break
        }
    }
}
