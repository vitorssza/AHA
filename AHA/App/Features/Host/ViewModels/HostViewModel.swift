//
//  HostViewModel.swift
//  AHA
//
//  Created by Pedro Henrique Hossaka Teruel on 30/11/26.
//

import Foundation
import Observation

@Observable
@MainActor
final class HostViewModel {
    
    private(set) var room: Room
    private(set) var isHosting: Bool = false
    var errorMessage: String?
    
    var players: [Player] {
        room.players
    }
    
    var playerCount: Int {
        room.players.count
    }
    
    var schedule: [GameSchedule] {
        room.schedule
    }
    
    private let networkService: HostNetworkService
    private let hostPlayer: Player
    private var peerToPlayerID: [UUID: UUID] = [:]
    private let maxPlayers = 8
    
    init(
        hostName: String,
        hostIcon: ProfileIcon,
        networkService: HostNetworkService? = nil
    ) {
        let trimmedName = hostName.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalName = trimmedName.isEmpty ? "Host" : trimmedName
        let host = Player(
            name: finalName,
            avatarSymbol: hostIcon.rawValue,
            isHost: true,
            assignedColor: RoomColor.allCases.first
        )
        
        self.hostPlayer = host
        self.room = Room(
            roomName: "Sala de\n\(finalName)",
            players: [host],
            schedule: [],
            phase: .lobby
        )
        self.networkService = networkService ?? HostNetworkService()
        bindNetworkCallbacks()
    }
    
    //manda o estado completo da sala. E o guest abre a GuestLobbyView
    private func broadcastRoom() async {
        guard let envelope = try? NetworkEnvelope.make(
            senderID: hostPlayer.id,
            kind: .roomSnapshot,
            content: room
        )
                else {
            return
        }
        await networkService.broadcast(envelope)
    }
    
    //remove um guest se ele sair ou perder a conexao. E atualiza os outros guests
    private func removePlayer(forPeerID peerID: UUID) {
        guard let playerID = peerToPlayerID.removeValue(forKey: peerID) else {
            return
        }
        room.players.removeAll() { $0.id == playerID }
        Task {
            await broadcastRoom() }
    }
    
    //responsavel pelo envio das entradas e saidas dos guests
    private func handleEnvelope(from peerID: UUID, envelope: NetworkEnvelope) {
        switch envelope.kind {
            
        case .joinRequest:
            guard var incomingPlayer = try? envelope.decode(Player.self) else {
                return
            }
            registerGuest(incomingPlayer: &incomingPlayer, peerID: peerID)
            
        case .playerLeft:
            removePlayer(forPeerID: peerID)
            
        default:
            break
        }
    }
    
    //conecta a HostNetworkService aos métodos dessa ViewModel
    private func bindNetworkCallbacks() {
        networkService.onHostingStateChanged = { [weak self] hosting in
            self?.isHosting = hosting
        }
        
        networkService.onMessageReceived = { [weak self] peerID, envelope in
            self?.handleEnvelope(from: peerID, envelope: envelope)
        }
        
        networkService.onPeerDisconnected = { [weak self] peerID in
            self?.removePlayer(forPeerID: peerID)
        }
        
        networkService.onError = { [weak self] message in
            self?.errorMessage = message
        }
    }
    
    //inicia o anuncio Bonjour da Info.plist para os guest conseguir encontrar a sala
    func startRoom() {
        guard !isHosting else {
            return
        }
        do {
            try networkService.startHosting(roomName: hostPlayer.name)
        } catch {
            errorMessage = "Não foi possível criar a sala: \(error.localizedDescription)"
        }
    }
    
    //avisa aos guest que a sala fechou e encerra o NWListener
    func closeRoom() {
        let service =  networkService
        let hostID = hostPlayer.id
        peerToPlayerID.removeAll()
        isHosting = false
        Task {
            if let envelope = try? NetworkEnvelope.make(
                senderID: hostID,
                kind: .sessionEnded,
                content: true)
            {
                await service.broadcast(envelope)
            }
            service.stopHosting()
        }
    }
    
    //salva o jogo escolhido e sincroniza a room com os convidados
    func setGame(_ game: GameSchedule, at slotIndex: Int) {
        if room.schedule.indices.contains(slotIndex) {
            room.schedule[slotIndex] = game
        } else if room.schedule.count < 3 {
            room.schedule.append(game)
        }
        
        Task {
            await broadcastRoom()
        }
    }
    
    //processa a entrada de um guest, respeita o limite da sala e sincroniza os aparelhos conectados
    private func registerGuest(incomingPlayer: inout Player, peerID: UUID) {
        if let existingPlayerID = peerToPlayerID[peerID],
           let index = room.players.firstIndex(where: { $0.id == existingPlayerID }) {
            incomingPlayer.isHost = false
            incomingPlayer.assignedColor = room.players[index].assignedColor
            room.players[index] = incomingPlayer
            Task { await broadcastRoom() }
            return
        }
        
        //atribui uma cor aleatoria
        guard room.players.count < maxPlayers else {
            networkService.disconnectPeer(peerID)
            return
        }
        
        let usedColors = Set(room.players.compactMap(\.assignedColor))
        let availableColor = RoomColor.allCases.first { !usedColors.contains($0) } ?? .pink
        
        incomingPlayer.isHost = false
        incomingPlayer.assignedColor = availableColor
        
        peerToPlayerID[peerID] = incomingPlayer.id
        room.players.append(incomingPlayer)
        
        Task { await broadcastRoom() }
    }
    
}



