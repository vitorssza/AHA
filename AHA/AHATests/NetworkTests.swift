//
//  NetworkTests.swift
//  AHATests
//
//  Created by Vitor Silva Souza on 30/11/26.
//

import Foundation
import Network
import Testing
@testable import AHA

/// A test payload used to verify that network encoding preserves its fields.
private nonisolated struct MessageTestNetwork: Codable, Equatable, Sendable {
    let text: String
}

/// Tests for Bonjour configuration, envelope encoding, connection errors, and host–guest lobby
/// communication.
@MainActor
struct NetworkTests {
    
    @Test("Verifica se o Bonjour e o modo Peer-to-Peer estão funcionando")
    func configurationNetwork() {
        let params = NetworkConfiguration.makeParameters()
        #expect(NetworkConfiguration.bonjourServiceType == "_partygame._tcp")
        #expect(params.includePeerToPeer == true)
    }
    
    @Test("Verifica se o NetworkEnvelope empacota e decodifica dados sem perda")
    func envelopeCodable() throws {
        let original = MessageTestNetwork(text: "Oi")
        
        let envelope = try NetworkEnvelope.make(
            senderID: UUID(),
            kind: .gameEvent,
            content: original
        )
        let decodable = try envelope.decode(MessageTestNetwork.self)
        #expect(decodable == original)
    }
    
    @Test("Verifica se o envio falha corretamente quando não tem sala conectada")
    func sendNoConnection() async {
        let guest = GuestNetworkService()
        let envelope = NetworkEnvelope(senderID: UUID(), kind: .joinRequest)
        
        await #expect(throws: NetworkServiceError.self) {
            try await guest.sendToHost(envelope)
        }
    }
    
    @Test
    func connectionBasicHostGuest() async throws {
        let host = HostNetworkService()
        let guest = GuestNetworkService()
        let roomtheName = "SalaTeste-\(Int.random(in: 100...999))"
        
        defer {
            guest.disconnect()
            host.stopHosting()
        }
        
        //host abre a sala
        try host.startHosting(roomName: roomtheName)
        #expect(await awaiting { host.isHosting })
        
        //convidado busca uma sala
        guest.startBrowsing()
        #expect(await awaiting {
            guest.discoveredRooms.contains { $0.name == roomtheName }
        })
        
        //convidado conectar na sala encontrada
        let room = try #require(guest.discoveredRooms.first { $0.name == roomtheName })
        guest.connect(to: room)
        #expect(await awaiting {
            guest.connectionState == .ready && host.connectedPeerIDs.count == 1
        })
        
        //convidado envia uma mensagem e Host recebe
        var textReceived: String?
        host.onMessageReceived = { _, envelope in
            textReceived = try? envelope.decode(MessageTestNetwork.self).text
        }
        
        let envelope = try NetworkEnvelope.make(
            senderID: UUID(),
            kind: .gameEvent,
            content: MessageTestNetwork(text: "Ping")
        )
        try await guest.sendToHost(envelope)
        
        #expect(await awaiting { textReceived == "Ping" })
    }
    
    @Test
    func hostAndGuestViewModelsLobbyFlow() async throws {
        let hostName = "Host-\(Int.random(in: 100...999))"
        let hostViewModel = HostViewModel(hostName: hostName, hostIcon: .dog)
        let guestViewModel = GuestViewModel()
        
        defer {
            guestViewModel.leaveRoom()
            hostViewModel.closeRoom()
        }
        
        hostViewModel.startRoom()
        #expect(await awaiting {
            hostViewModel.isHosting
        })
        
        guestViewModel.startSearching()
        #expect(await awaiting {
            guestViewModel.discoveredRooms.contains {
                $0.name == hostName }
        })
        
        let discovered = try #require(guestViewModel.discoveredRooms.first {
            $0.name == hostName
        })
        guestViewModel.joinRoom(
            discovered, playerName: "Convidado", icon: .dog)
        
        #expect(await awaiting {
            guestViewModel.isInRoom &&
            hostViewModel.playerCount == 2 &&
            guestViewModel.room?.players.count == 2
        })
        
        guestViewModel.leaveRoom()
        #expect(await awaiting {
            !guestViewModel.isInRoom && hostViewModel.playerCount == 1
        })
    }
    
    
    private func awaiting(
        timeout: Duration = .seconds(3),
        condition: () -> Bool
    ) async -> Bool {
        let limit = ContinuousClock.now + timeout
        while !condition() {
            if ContinuousClock.now >= limit {
                return false
            }
            try? await Task.sleep(for: .milliseconds(30))
        }
        return true
    }
}
