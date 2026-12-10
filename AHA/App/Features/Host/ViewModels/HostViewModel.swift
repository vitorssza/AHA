//
//  HostViewModel.swift
//  AHA
//
//  Created by Pedro Henrique Hossaka Teruel on 30/11/26.
//

import Foundation
import Observation

/// The owner of the room roster, schedule, and session phase on the host.
///
/// It associates connections with players and broadcasts a new room snapshot when shared state
/// changes.
@Observable
@MainActor
final class HostViewModel {
    
    private(set) var room: Room
    private(set) var isHosting: Bool = false
    var errorMessage: String?
    var onGameEvent: ((Data) -> Void)?
    
    var players: [Player] {
        room.players
    }
    
    var playerCount: Int {
        room.players.count
    }
    
    var schedule: [GameSchedule] {
        room.schedule
    }

    var hostID: UUID {
        hostPlayer.id
    }

    var isSessionActive: Bool {
        if case .lobby = room.phase { return false }
        return true
    }
    
    private let networkService: HostNetworkService
    private let hostPlayer: Player
    private var peerToPlayerID: [UUID: UUID] = [:]
    private var pendingDisconnectTasks: [UUID: Task<Void, Never>] = [:]
    let minPlayers = 2
    private let maxPlayers = 8
    private let disconnectGraceSeconds: UInt64 = 30

    /// Whether the room has at least two players and a nonempty schedule.
    var canStartSession: Bool {
        !room.schedule.isEmpty && room.players.count >= minPlayers
    }
    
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
            assignedColor: RoomColor.allCases.randomElement()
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
    
    /// Removes a departing player immediately in the lobby or on explicit leave.
    ///
    /// An unexpected disconnect during play starts a grace period.
    private func removePlayer(forPeerID peerID: UUID, immediate: Bool = false) {
        guard let playerID = peerToPlayerID.removeValue(forKey: peerID) else {
            return
        }

        if immediate || room.phase == .lobby {
            pendingDisconnectTasks.removeValue(forKey: playerID)?.cancel()
            room.disconnectedPlayerIDs.remove(playerID)
            room.players.removeAll { $0.id == playerID }
            if case .playing = room.phase, room.players.count <= 1 {
                room.phase = .finished
            }
            Task {
                await broadcastRoom()
            }
            return
        }

        room.disconnectedPlayerIDs.insert(playerID)
        Task {
            await broadcastRoom()
        }

        pendingDisconnectTasks[playerID]?.cancel()
        pendingDisconnectTasks[playerID] = Task { [weak self] in
            try? await Task.sleep(for: .seconds(self?.disconnectGraceSeconds ?? 30))
            guard let self, !Task.isCancelled else { return }
            self.pendingDisconnectTasks.removeValue(forKey: playerID)
            self.room.disconnectedPlayerIDs.remove(playerID)
            self.room.players.removeAll { $0.id == playerID }
            if case .playing = self.room.phase, self.room.players.count <= 1 {
                self.room.phase = .finished
            }
            await self.broadcastRoom()
        }
    }
    
    private func handleEnvelope(from peerID: UUID, envelope: NetworkEnvelope) {
        switch envelope.kind {
            
        case .joinRequest:
            guard var incomingPlayer = try? envelope.decode(Player.self) else {
                return
            }
            registerGuest(incomingPlayer: &incomingPlayer, peerID: peerID)
            
        case .playerLeft:
            removePlayer(forPeerID: peerID, immediate: true)

        case .gameEvent:
            onGameEvent?(envelope.payload)

        default:
            break
        }
    }
    
    private func bindNetworkCallbacks() {
        networkService.onHostingStateChanged = { [weak self] hosting in
            self?.isHosting = hosting
        }
        
        networkService.onMessageReceived = { [weak self] peerID, envelope in
            self?.handleEnvelope(from: peerID, envelope: envelope)
        }
        
        networkService.onPeerDisconnected = { [weak self] peerID in
            self?.removePlayer(forPeerID: peerID, immediate: false)
        }
        
        networkService.onError = { [weak self] message in
            self?.errorMessage = message
        }
    }
    
    /// Advertises the host’s room name, icon, and assigned color for nearby guests to discover.
    func startRoom() {
        guard !isHosting else {
            return
        }
        do {
            try networkService.startHosting(
                roomName: hostPlayer.name,
                hostIconRaw: hostPlayer.avatarSymbol,
                hostColorRaw: hostPlayer.assignedColor?.rawValue
            )
        } catch {
            errorMessage = "Não foi possível criar a sala: \(error.localizedDescription)"
        }
    }
    
    /// Cancels pending player removals, broadcasts the session-ending message, and stops hosting.
    func closeRoom() {
        let service = networkService
        let hostID = hostPlayer.id
        pendingDisconnectTasks.values.forEach { $0.cancel() }
        pendingDisconnectTasks.removeAll()
        peerToPlayerID.removeAll()
        room.disconnectedPlayerIDs.removeAll()
        room.players = [hostPlayer]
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
    
    /// Replaces an existing slot or appends an entry when fewer than three slots are occupied, then
    /// publishes the schedule.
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

    /// Removes the indicated slot and publishes the resulting schedule if the index exists.
    func removeGame(at slotIndex: Int) {
        guard room.schedule.indices.contains(slotIndex) else { return }
        room.schedule.remove(at: slotIndex)
        Task {
            await broadcastRoom()
        }
    }

    /// Moves the room to the first scheduled game once the minimum roster and schedule requirements
    /// are met.
    func startSession() {
        guard canStartSession else { return }
        room.phase = .playing(gameIndex: 0)
        Task {
            await broadcastRoom()
        }
    }
    
    private func nextDefaultGuestName() -> String {
        let existingNames = Set(room.players.map(\.name))
        var number = 1
        while existingNames.contains("Jogador \(number)") {
            number += 1
        }
        return "Jogador \(number)"
    }

    /// Advances the schedule index, marking the session finished when the current entry was the
    /// last.
    func advanceToNextGame() {
        guard case .playing(let currentIndex) = room.phase else { return }
        let nextIndex = currentIndex + 1
        if room.schedule.indices.contains(nextIndex) {
            room.phase = .playing(gameIndex: nextIndex)
        } else {
            room.phase = .finished
        }
        Task {
            await broadcastRoom()
        }
    }

    /// Returns the room to the lobby with its roster and schedule, clearing pending disconnect
    /// timers and markers.
    func playAgain() {
        pendingDisconnectTasks.values.forEach { $0.cancel() }
        pendingDisconnectTasks.removeAll()
        room.disconnectedPlayerIDs.removeAll()
        room.phase = .lobby
        Task {
            await broadcastRoom()
        }
    }

    /// Wraps the current game’s payload in an envelope and broadcasts it to connected guests.
    func sendGameEvent(_ data: Data) async {
        let envelope = NetworkEnvelope(
            senderID: hostPlayer.id,
            kind: .gameEvent,
            payload: data
        )
        await networkService.broadcast(envelope)
    }
    
    /// Reconciles a join with an existing player or peer before assigning a new guest a name,
    /// color, and roster position.
    private func registerGuest(incomingPlayer: inout Player, peerID: UUID) {
        let trimmedName = incomingPlayer.name.trimmingCharacters(in: .whitespacesAndNewlines)

        // CAMINHO 1: Já estava na sala (mesmo player.id) -> mantém o nome antigo se veio vazio
        if let existingIndex = room.players.firstIndex(where: { $0.id == incomingPlayer.id }) {
            pendingDisconnectTasks.removeValue(forKey: incomingPlayer.id)?.cancel()
            room.disconnectedPlayerIDs.remove(incomingPlayer.id)
            peerToPlayerID[peerID] = incomingPlayer.id
            incomingPlayer.isHost = false
            incomingPlayer.assignedColor = room.players[existingIndex].assignedColor
            incomingPlayer.name = trimmedName.isEmpty ? room.players[existingIndex].name : trimmedName
            room.players[existingIndex] = incomingPlayer
            Task { await broadcastRoom() }
            return
        }

        // CAMINHO 2: Já estava na sala (mesmo peerID) -> mantém o nome antigo se veio vazio
        if let existingPlayerID = peerToPlayerID[peerID],
           let index = room.players.firstIndex(where: { $0.id == existingPlayerID }) {
            pendingDisconnectTasks.removeValue(forKey: existingPlayerID)?.cancel()
            room.disconnectedPlayerIDs.remove(existingPlayerID)
            incomingPlayer.isHost = false
            incomingPlayer.assignedColor = room.players[index].assignedColor
            incomingPlayer.name = trimmedName.isEmpty ? room.players[index].name : trimmedName
            room.players[index] = incomingPlayer
            Task { await broadcastRoom() }
            return
        }
        
        guard room.players.count < maxPlayers else {
            networkService.disconnectPeer(peerID)
            return
        }
        
        let usedColors = Set(room.players.compactMap(\.assignedColor))
        let availableColors = RoomColor.allCases.filter { !usedColors.contains($0) }
        let availableColor = availableColors.randomElement() ?? .pink
        
        // CAMINHO 3: Jogador novo -> se veio vazio, vira "Jogador 1", "Jogador 2", ...
        incomingPlayer.name = trimmedName.isEmpty ? nextDefaultGuestName() : trimmedName
        incomingPlayer.isHost = false
        incomingPlayer.assignedColor = availableColor
        
        peerToPlayerID[peerID] = incomingPlayer.id
        room.players.append(incomingPlayer)
        
        Task { await broadcastRoom() }
    }
    
}



