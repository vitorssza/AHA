//
//  GuestViewModel.swift
//  AHA
//
//  Created by Vitor Silva Souza on 02/12/26.
//

import Foundation
import Observation

@Observable
@MainActor
final class GuestViewModel {
    private(set) var discoveredRooms: [DiscoveredRoom] = []
    private(set) var connectionState: PeerConnection.State = .setup
    private(set) var room: Room?
    var errorMessage: String?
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
    private let stableLocalID = UUID()
    private var pendingPlayer: Player?
    private var lastTargetRoom: DiscoveredRoom?
    private var pendingGameEvents: [Data] = []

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

    func startSearching() {
        networkService.startBrowsing()
    }

    func stopSearching() {
        networkService.stopBrowsing()
    }

    func refreshSearch() {
        networkService.stopBrowsing()
        networkService.startBrowsing()
    }

    func reconnectIfNeeded() {
        guard let targetRoom = lastTargetRoom,
              pendingPlayer != nil,
              connectionState != .ready,
              connectionState != .preparing else { return }
        networkService.connect(to: targetRoom)
    }

    func joinRoom(_ targetRoom: DiscoveredRoom, playerName: String, icon: ProfileIcon) {
        let trimmedName = playerName.trimmingCharacters(in: .whitespacesAndNewlines)

        pendingPlayer = Player(
            id: stableLocalID,
            name: trimmedName,
            avatarSymbol: icon.rawValue,
            isHost: false
        )

        networkService.connect(to: targetRoom)
    }

    func sendGameEvent(_ data: Data) async throws {
        let senderID = pendingPlayer?.id ?? UUID()
        let envelope = NetworkEnvelope(
            senderID: senderID,
            kind: .gameEvent,
            payload: data
        )
        try await networkService.sendToHost(envelope)
    }

    func leaveRoom() {
        if let player = pendingPlayer {
            Task {
                if let envelope = try? NetworkEnvelope.make(
                    senderID: player.id,
                    kind: .playerLeft,
                    content: player.id
                ) {
                    try? await networkService.sendToHost(envelope)
                }
                networkService.disconnect()
            }
        } else {
            networkService.disconnect()
        }

        room = nil
        pendingPlayer = nil
        lastTargetRoom = nil
        pendingGameEvents.removeAll()
    }

    private func bindNetworkCallbacks() {
        networkService.onRoomsUpdated = { [weak self] rooms in
            self?.discoveredRooms = rooms
        }

        networkService.onConnectionStateChanged = { [weak self] state in
            guard let self else { return }
            self.connectionState = state

            if state == .ready {
                Task {
                    await self.sendJoinRequest()
                    self.onReconnected?()
                }
            } else if case .failed = state {
                Task {
                    try? await Task.sleep(for: .seconds(1))
                    self.reconnectIfNeeded()
                }
            } else if state == .cancelled {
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
