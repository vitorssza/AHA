//
//  GameViewModelsTests.swift
//  AHATests
//
//  Created by Juan Gabriel Borsacchi Marques on 09/12/26.
//

import Foundation
import Testing
@testable import AHA

/// Shared player and encoded-event fixtures for game view model tests.
private enum TestFixtures {
    static func players(_ count: Int = 3) -> [Player] {
        (1...count).map { index in
            Player(
                name: index == 1 ? "Host" : "P\(index)",
                avatarSymbol: ProfileIcon.bunny.rawValue,
                isHost: index == 1,
                assignedColor: RoomColor.allCases[index % RoomColor.allCases.count]
            )
        }
    }

    static func encode<T: Encodable>(_ value: T) throws -> Data {
        try JSONEncoder().encode(value)
    }
}

/// An actor that counts emitted payloads across asynchronous game callbacks.
private actor PayloadRecorder {
    private(set) var count = 0
    func record(_ data: Data) { count += 1 }
}

/// Verifies general-theme coverage and exclusion of previously drawn words.
@MainActor
struct WordCatalogTests {

    @Test("Geral contém palavras de todos os temas")
    func generalIncludesAllThemes() {
        let general = Set(WordCatalog.words(for: .general))
        for theme in WordTheme.allCases where theme != .general {
            let words = WordCatalog.words(for: theme)
            #expect(!words.isEmpty)
            #expect(words.allSatisfy { general.contains($0) })
        }
    }

    @Test("randomEntry evita palavras já usadas")
    func randomEntryExcludesUsedWords() {
        let all = WordCatalog.words(for: .animals)
        let entry = WordCatalog.randomEntry(for: .animals, excluding: Set(all.dropLast()))
        #expect(entry.actualTheme == .animals)
        #expect(entry.word == all.last)
    }
}

/// Checks voting readiness, round advancement, and state replies from the host.
@MainActor
struct ImpostorViewModelTests {

    @Test("Votação só abre com 100% dos jogadores e destrava se alguém sair")
    func votingRequiresAllActivePlayers() throws {
        let players = TestFixtures.players(3)
        let vm = ImpostorViewModel(players: players, localPlayerID: players[0].id, isHost: true)
        vm.startGame()

        vm.requestVote()
        vm.handleReceivedEvent(try TestFixtures.encode(ImpostorNetworkAction.requestVote(playerID: players[1].id)))
        #expect(vm.state?.isVotingOpen == false)

        // Eliminando o 3º jogador, os 2 restantes já completam a votação
        vm.updatePlayers(Array(players.prefix(2)))
        #expect(vm.state?.isVotingOpen == true)
    }

    @Test("Avança rodadas e finaliza na última")
    func roundsAndFinish() {
        let players = TestFixtures.players(3)
        var finished = false
        let vm = ImpostorViewModel(
            players: players,
            localPlayerID: players[0].id,
            isHost: true,
            totalRounds: 2,
            onFinishGame: { finished = true }
        )

        vm.startGame()
        vm.nextRoundOrFinish()
        #expect(vm.currentRound == 2)
        #expect(!finished)

        vm.nextRoundOrFinish()
        #expect(finished)
    }

    @Test("Host reenvia estado ao receber requestState")
    func resendsStateOnRequest() async throws {
        let players = TestFixtures.players(3)
        let recorder = PayloadRecorder()
        let vm = ImpostorViewModel(
            players: players,
            localPlayerID: players[0].id,
            isHost: true,
            sendEvent: { await recorder.record($0) }
        )

        vm.startGame()
        try await Task.sleep(for: .milliseconds(30))
        let before = await recorder.count

        vm.handleReceivedEvent(try TestFixtures.encode(ImpostorNetworkAction.requestState))
        try await Task.sleep(for: .milliseconds(30))
        #expect(await recorder.count == before + 1)
    }
}

/// Checks local card visibility and host replies to state requests.
@MainActor
struct QuemSouEuViewModelTests {

    @Test("Destaca em rosa e oculta palavra apenas de Você")
    func cardHighlightsAndHidesLocalPlayer() {
        let players = TestFixtures.players(2)
        let vm = QuemSouEuViewModel(players: players, localPlayerID: players[0].id, isHost: true)
        vm.startGame()

        let me = vm.cardItems.first { $0.id == players[0].id }
        let other = vm.cardItems.first { $0.id == players[1].id }

        #expect(me?.displayName == "Você")
        #expect(me?.isWordHidden == true)
        #expect(me?.isHighlighted == true)
        #expect(other?.isWordHidden == false)
        #expect(other?.isHighlighted == false)
    }

    @Test("Host reenvia estado ao receber requestState")
    func resendsStateOnRequest() async throws {
        let players = TestFixtures.players(2)
        let recorder = PayloadRecorder()
        let vm = QuemSouEuViewModel(
            players: players,
            localPlayerID: players[0].id,
            isHost: true,
            sendEvent: { await recorder.record($0) }
        )

        vm.startGame()
        try await Task.sleep(for: .milliseconds(30))
        let before = await recorder.count

        vm.handleReceivedEvent(try TestFixtures.encode(QuemSouEuNetworkAction.requestState))
        try await Task.sleep(for: .milliseconds(30))
        #expect(await recorder.count == before + 1)
    }
}

/// Checks performer-only completion and replacement of a performer who leaves.
@MainActor
struct MimicaViewModelTests {

    @Test("Apenas o mímico encerra a rodada e novo mímico é sorteado se ele sair")
    func mimicControlAndFallback() throws {
        let players = TestFixtures.players(3)
        let vm = MimicaViewModel(players: players, localPlayerID: players[0].id, isHost: true, totalRounds: 2)

        let state = MimicaGameState(
            round: 1,
            totalRounds: 2,
            themeHint: "Animais",
            secretWord: "Gato",
            mimicPlayerID: players[2].id
        )
        vm.handleReceivedEvent(try TestFixtures.encode(MimicaNetworkAction.syncState(state)))

        // Host não é o mímico -> não avança
        vm.finishCurrentRound()
        #expect(vm.currentRound == 1)

        // Se o mímico sair, sorteia outro entre os restantes
        vm.updatePlayers(Array(players.prefix(2)))
        #expect(vm.state?.mimicPlayerID != players[2].id)

        // Mímico atual (quem quer que seja) enviando finishRound avança a rodada
        if let activeMimic = vm.state?.mimicPlayerID {
            vm.handleReceivedEvent(try TestFixtures.encode(MimicaNetworkAction.finishRound(senderID: activeMimic)))
            #expect(vm.currentRound == 2)
        }
    }
}

/// Checks session start eligibility and how the host edits the game schedule.
@MainActor
struct HostViewModelTests {

    @Test("Exige mínimo de 3 jogadores e gerencia slots")
    func minPlayersAndSchedule() {
        let vm = HostViewModel(hostName: "Juan", hostIcon: .bunny)
        vm.setGame(GameSchedule(idGame: .impostor, rounds: 2, theme: "Geral"), at: 0)
        vm.setGame(GameSchedule(idGame: .mimic, rounds: 1, theme: "Ações"), at: 1)

        #expect(vm.minPlayers == 3)
        #expect(vm.canStartSession == false)

        vm.startSession()
        #expect(vm.room.phase == .lobby)

        vm.removeGame(at: 0)
        #expect(vm.room.schedule.count == 1)
    }
}
