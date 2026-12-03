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

    var isInRoom: Bool { room != nil }

    private let networkService: GuestNetworkService
    private var pendingPlayer: Player?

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

    func joinRoom(_ targetRoom: DiscoveredRoom, playerName: String, icon: ProfileIcon) {
        let trimmedName = playerName.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalName = trimmedName.isEmpty ? "Jogador" : trimmedName

        pendingPlayer = Player(
            name: finalName,
            avatarSymbol: icon.rawValue,
            isHost: false
        )

        networkService.connect(to: targetRoom)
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
    }

    private func bindNetworkCallbacks() {
        networkService.onRoomsUpdated = { [weak self] rooms in
            self?.discoveredRooms = rooms
        }

        networkService.onConnectionStateChanged = { [weak self] state in
            guard let self else { return }
            self.connectionState = state

            if state == .ready {
                Task { await self.sendJoinRequest() }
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
        default:
            break
        }
    }
}
