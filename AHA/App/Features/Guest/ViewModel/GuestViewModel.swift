//
//  GuestViewModel.swift
//  AHA
//
//  Created by Vitor Silva Souza on 02/12/26.
//

import Foundation
import Observation

/// The guest’s local copy of the host’s room and connection state.
///
/// It submits the player’s join request, applies room snapshots, and buffers game events until a game registers its handler.
@Observable
@MainActor
final class GuestViewModel {
    private(set) var discoveredRooms: [DiscoveredRoom] = []
    private(set) var connectionState: PeerConnection.State = .setup
    private(set) var room: Room?
    var errorMessage: String?
    /// Receives game payloads.
    ///
    /// Installing a handler drains buffered events in arrival order.
    var onGameEvent: ((Data) -> Void)? {
        didSet {
            guard let onGameEvent, !pendingGameEvents.isEmpty else { return }
            let events = pendingGameEvents
            pendingGameEvents.removeAll()
            events.forEach { onGameEvent($0) }
        }
    }
    var onReconnected: (() -> Void)?
    
    var isInRoom: Bool { room != nil }
    var localPlayerID: UUID? { pendingPlayer?.id }
    
    var isSessionActive: Bool {
        guard let room else { return false }
        if case .lobby = room.phase { return false }
        return true
    }
    
    private let networkService: GuestNetworkService
    private let stableLocalID: UUID = {
        let key = "aha.localPlayerID"
        if let saved = UserDefaults.standard.string(forKey: key),
           let uuid = UUID(uuidString: saved) {
            return uuid
        }
        let newID = UUID()
        UserDefaults.standard.set(newID.uuidString, forKey: key)
        return newID
    }()
    private var pendingPlayer: Player?
    private var lastTargetRoom: DiscoveredRoom?
    private var pendingGameEvents: [Data] = []
    private var reconnectTask: Task<Void, Never>?
    
    init(
        networkService: GuestNetworkService? = nil,
        discoveredRooms: [DiscoveredRoom] = [],
        room: Room? = nil
    ) {
        self.networkService = networkService ?? GuestNetworkService()
        self.discoveredRooms = discoveredRooms
        self.room = room
        bindNetworkCallbacks()
    }
    
    /// Starts Bonjour discovery and publishes rooms as results arrive.
    func startSearching() {
        networkService.startBrowsing()
    }
    
    /// Stops discovery and clears the current search results.
    func stopSearching() {
        networkService.stopBrowsing()
    }
    
    /// Discards the current discovery results and starts a new browser.
    func refreshSearch() {
        networkService.stopBrowsing()
        networkService.startBrowsing()
    }
    
    /// Attempts a connection when a target and pending player are available and the connection is
    /// neither preparing nor ready, restarting Bonjour discovery after 3s if needed.
    func reconnectIfNeeded() {
        guard let targetRoom = lastTargetRoom,
              pendingPlayer != nil,
              connectionState != .ready,
              connectionState != .preparing else { return }
        
        networkService.connect(to: targetRoom)
        
        guard reconnectTask == nil else { return }
        reconnectTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(3))
            guard let self, !Task.isCancelled, self.connectionState != .ready else { return }
            self.networkService.startBrowsing()
        }
    }
    
    /// Prepares the guest identity and connects to the chosen endpoint.
    ///
    /// The join request is sent when the connection becomes ready.
    func joinRoom(_ targetRoom: DiscoveredRoom, playerName: String, icon: ProfileIcon) {
        let trimmedName = playerName.trimmingCharacters(in: .whitespacesAndNewlines)
        
        lastTargetRoom = targetRoom
        pendingPlayer = Player(
            id: stableLocalID,
            name: trimmedName,
            avatarSymbol: icon.rawValue,
            isHost: false
        )
        
        networkService.connect(to: targetRoom)
    }
    
    /// Wraps a game action in an envelope and sends it to the host.
    ///
    /// Transport errors propagate to the caller.
    func sendGameEvent(_ data: Data) async throws {
        let senderID = pendingPlayer?.id ?? UUID()
        let envelope = NetworkEnvelope(
            senderID: senderID,
            kind: .gameEvent,
            payload: data
        )
        try await networkService.sendToHost(envelope)
    }
    
    /// Attempts to notify the host of the departure, disconnects, and discards the guest’s room state and queued events.
    func leaveRoom() {
        reconnectTask?.cancel()
        reconnectTask = nil
        if let player = pendingPlayer {
            room = nil
            pendingPlayer = nil
            lastTargetRoom = nil
            pendingGameEvents.removeAll()

            Task { [weak self] in
                if let envelope = try? NetworkEnvelope.make(
                    senderID: player.id,
                    kind: .playerLeft,
                    content: player.id
                ) {
                    try? await self?.networkService.sendToHost(envelope)
                }
                guard let self, self.pendingPlayer == nil else { return }
                self.networkService.disconnect()
            }
        } else {
            room = nil
            pendingPlayer = nil
            lastTargetRoom = nil
            pendingGameEvents.removeAll()
            networkService.disconnect()
        }
    }
    
    private func bindNetworkCallbacks() {
        networkService.onRoomsUpdated = { [weak self] rooms in
            guard let self else { return }
            self.discoveredRooms = rooms
            if let target = self.lastTargetRoom,
               self.pendingPlayer != nil,
               self.connectionState != .ready,
               self.connectionState != .preparing,
               let freshRoom = rooms.first(where: { $0.name == target.name }) {
                self.lastTargetRoom = freshRoom
                self.networkService.connect(to: freshRoom)
            }
        }
        
        networkService.onConnectionStateChanged = { [weak self] state in
            guard let self else { return }
            self.connectionState = state
            
            if state == .ready {
                self.reconnectTask?.cancel()
                self.reconnectTask = nil
                Task {
                    await self.sendJoinRequest()
                    self.onReconnected?()
                }
            } else if case .failed = state {
                Task {
                    try? await Task.sleep(for: .seconds(1))
                    self.reconnectIfNeeded()
                }
            } else if case .waiting = state {
                Task {
                    try? await Task.sleep(for: .seconds(2))
                    if case .waiting = self.connectionState {
                        self.reconnectIfNeeded()
                    }
                }
            } else if state == .cancelled {
                self.reconnectTask?.cancel()
                self.reconnectTask = nil
                self.room = nil
            }
        }
        
        networkService.onMessageReceived = { [weak self] envelope in
            self?.handleEnvelope(envelope)
        }
        
        networkService.onError = { [weak self] message in
            self?.errorMessage = message
        }
    }
    
    private func sendJoinRequest() async {
        guard let player = pendingPlayer else { return }
        do {
            let envelope = try NetworkEnvelope.make(
                senderID: player.id,
                kind: .joinRequest,
                content: player
            )
            try await networkService.sendToHost(envelope)
        } catch {
            errorMessage = "Não foi possível enviar o pedido de entrada."
        }
    }
    
    private func handleEnvelope(_ envelope: NetworkEnvelope) {
        switch envelope.kind {
        case .roomSnapshot:
            if let updatedRoom = try? envelope.decode(Room.self) {
                self.room = updatedRoom
            }
        case .sessionEnded:
            networkService.disconnect()
            self.room = nil
        case .gameEvent:
            if let onGameEvent {
                onGameEvent(envelope.payload)
            } else {
                pendingGameEvents.append(envelope.payload)
            }
        default:
            break
        }
    }
}
