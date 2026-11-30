//
//  GuestNetworkService.swift
//  AHA
//
//  Created by Vitor Silva Souza on 30/11/26.
//

import Foundation
import Network

public struct DiscoveredRoom: Identifiable, Hashable, Sendable {
    public let id: String
    public let name: String
    public let endpoint: NWEndpoint
    
    public init(endpoint: NWEndpoint) {
        self.endpoint = endpoint
        if case .service(let serviceName, _, _, _) = endpoint {
            self.name = serviceName
        } else {
            self.name = "Sala Local"
        }
        self.id = "\(self.name)-\(endpoint.hashValue)"
    }
}

@MainActor
public final class GuestNetworkService {
    public private(set) var discoveredRooms: [DiscoveredRoom] = []
    public private(set) var connectionState: PeerConnection.State = .setup
    
    private var browser: NWBrowser?
    private var hostConnection: PeerConnection?
    private let browserQueue = DispatchQueue(
        label: "com.partygame.network.guest.browser",
        qos: .userInitiated
    )
    
    public var onRoomsUpdated: (([DiscoveredRoom]) -> Void)?
    public var onConnectionStateChanged: ((PeerConnection.State) -> Void)?
    public var onMessageReceived: ((NetworkEnvelope) -> Void)?
    public var onError: ((String) -> Void)?
    
    public init() {}
    
    public func startBrowsing() {
        stopBrowsing()
        
        let parameters = NetworkConfiguration.makeParameters()
        let descriptor = NWBrowser.Descriptor.bonjour(
            type: NetworkConfiguration.bonjourServiceType,
            domain: NetworkConfiguration.bonjourDomain
        )
        
        let newBrowser = NWBrowser(for: descriptor, using: parameters)
        
        newBrowser.stateUpdateHandler = { [weak self] newState in
            Task { @MainActor [weak self] in
                self?.handleBrowserState(newState)
            }
        }
        
        newBrowser.browseResultsChangedHandler = { [weak self] (results: Set<NWBrowser.Result>, _: Set<NWBrowser.Result.Change>) in
            Task { @MainActor [weak self] in
                self?.handleBrowseResults(results)
            }
        }
        
        self.browser = newBrowser
        newBrowser.start(queue: browserQueue)
    }
    
    public func stopBrowsing() {
        browser?.stateUpdateHandler = nil
        browser?.browseResultsChangedHandler = nil
        browser?.cancel()
        browser = nil
        discoveredRooms.removeAll()
        onRoomsUpdated?([])
    }
    
    public func connect(to room: DiscoveredRoom) {
        hostConnection?.cancel()
        
        let nwConnection = NWConnection(
            to: room.endpoint,
            using: NetworkConfiguration.makeParameters()
        )
        let peer = PeerConnection(connection: nwConnection)
        
        peer.onStateChange = { [weak self] _, state in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.connectionState = state
                self.onConnectionStateChanged?(state)
                
                if state == .ready {
                    self.stopBrowsing()
                }
            }
        }
        
        peer.onMessageReceived = { [weak self] _, envelope in
            Task { @MainActor [weak self] in
                self?.onMessageReceived?(envelope)
            }
        }
        
        self.hostConnection = peer
        peer.start()
    }
    
    public func sendToHost(_ envelope: NetworkEnvelope) async throws {
        guard let hostConnection else {
            throw NetworkServiceError.notConnectedToHost
        }
        try await hostConnection.send(envelope)
    }
    
    public func disconnect() {
        stopBrowsing()
        hostConnection?.cancel()
        hostConnection = nil
        connectionState = .cancelled
        onConnectionStateChanged?(.cancelled)
    }
    
    private func handleBrowserState(_ state: NWBrowser.State) {
        if case .failed(let error) = state {
            onError?("Erro ao buscar salas: \(error.localizedDescription)")
            stopBrowsing()
        }
    }
    
    private func handleBrowseResults(_ results: Set<NWBrowser.Result>) {
        let rooms = results
            .map { DiscoveredRoom(endpoint: $0.endpoint) }
            .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        
        self.discoveredRooms = rooms
        onRoomsUpdated?(rooms)
    }
}
