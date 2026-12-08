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
    public let hostIconRaw: String?
    public let hostColorRaw: String?
    
    public init(
        endpoint: NWEndpoint,
        hostIconRaw: String? = nil,
        hostColorRaw: String? = nil
    ) {
        self.endpoint = endpoint
        self.hostIconRaw = hostIconRaw
        self.hostColorRaw = hostColorRaw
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
        qos: .userInitiated)
    
    public var onRoomsUpdated: (([DiscoveredRoom]) -> Void)?
    public var onConnectionStateChanged: ((PeerConnection.State) -> Void)?
    public var onMessageReceived: ((NetworkEnvelope) -> Void)?
    public var onError: ((String) -> Void)?
    
    public init() {}
    
    public func startBrowsing() {
        stopBrowsing()
        let descriptor = NWBrowser.Descriptor.bonjourWithTXTRecord(
            type: NetworkConfiguration.bonjourServiceType,
            domain: NetworkConfiguration.bonjourDomain)
        
        let newBrowser = NWBrowser(for: descriptor, using: NetworkConfiguration.makeParameters())
        
        newBrowser.stateUpdateHandler = { [weak self] state in
            Task { @MainActor [weak self] in
                if case .failed(let error) = state {
                    self?.onError?("Erro ao buscar salas: \(error.localizedDescription)")
                    self?.stopBrowsing()
                }
            }
        }
        newBrowser.browseResultsChangedHandler = { [weak self] (results: Set<NWBrowser.Result>, _: Set<NWBrowser.Result.Change>) in
            Task { @MainActor [weak self] in
                self?.handleBrowseResults(results)
            }
        }
        browser = newBrowser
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
            using: NetworkConfiguration.makeParameters())
        
        let peer = PeerConnection(connection: nwConnection)
        
        peer.onStateChange = { [weak self] _, state in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.updatedState(state)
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
        hostConnection = peer
        peer.start()
    }
    
    public func sendToHost(_ envelope: NetworkEnvelope) async throws {
        guard let hostConnection else { throw NetworkServiceError.notConnectedToHost
        }
        try await hostConnection.send(envelope)
    }
    
    public func disconnect() {
        stopBrowsing()
        hostConnection?.cancel()
        hostConnection = nil
        updatedState(.cancelled)
    }
    
    private func updatedState(_ state: PeerConnection.State) {
        connectionState = state
        onConnectionStateChanged?(state)
    }
    
    private func handleBrowseResults(_ results: Set<NWBrowser.Result>) {
        discoveredRooms = results
            .map { result in
                var iconRaw: String?
                var colorRaw: String?
                if case .bonjour(let txt) = result.metadata {
                    iconRaw = txt["icon"]
                    colorRaw = txt["color"]
                }
                return DiscoveredRoom(
                    endpoint: result.endpoint,
                    hostIconRaw: iconRaw,
                    hostColorRaw: colorRaw
                )
            }
            .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        onRoomsUpdated?(discoveredRooms)
    }
}
