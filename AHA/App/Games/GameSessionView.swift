//
//  GameSessionView.swift
//  AHA
//
//  Created by Juan Gabriel Borsacchi Marques on 07/12/26.
//


import SwiftUI

struct GameSessionView: View {
    @State private var showExitConfirmation: Bool = false
    
    let room: Room
    let localPlayerID: UUID
    let isHost: Bool
    let sendEvent: @Sendable (Data) async throws -> Void
    let onRegisterEventHandler: (@escaping (Data) -> Void) -> Void
    let onNextGame: () -> Void
    let onPlayAgain: () -> Void
    let onExitSession: () -> Void
    
    init(
        room: Room = Room(roomName: ""),
        localPlayerID: UUID = UUID(),
        isHost: Bool = false,
        sendEvent: @escaping @Sendable (Data) async throws -> Void = { _ in },
        onRegisterEventHandler: @escaping (@escaping (Data) -> Void) -> Void = { _ in },
        onNextGame: @escaping () -> Void = {},
        onPlayAgain: @escaping () -> Void = {},
        onExitSession: @escaping () -> Void = {}
    ) {
        self.room = room
        self.localPlayerID = localPlayerID
        self.isHost = isHost
        self.sendEvent = sendEvent
        self.onRegisterEventHandler = onRegisterEventHandler
        self.onNextGame = onNextGame
        self.onPlayAgain = onPlayAgain
        self.onExitSession = onExitSession
    }
    
    var body: some View {
        switch room.phase {
        case .lobby:
            ZStack {
                Color("BackgroundColor")
                    .noise(opacity: 0.1)
                    .ignoresSafeArea()
                ProgressView()
                    .tint(.white)
            }
            
        case .playing(let index) where room.schedule.indices.contains(index):
            let schedule = room.schedule[index]
            let theme = WordTheme(rawValue: schedule.theme) ?? .general
            
            Group {
                switch schedule.idGame {
                case .impostor:
                    ImpostorGameContainer(
                        players: room.players,
                        localPlayerID: localPlayerID,
                        isHost: isHost,
                        totalRounds: schedule.rounds,
                        theme: theme,
                        sendEvent: sendEvent,
                        onRegisterEventHandler: onRegisterEventHandler,
                        onNextGame: onNextGame,
                        onExitSession: onExitSession
                    )
                    
                case .whoAmI:
                    QuemSouEuGameContainer(
                        players: room.players,
                        localPlayerID: localPlayerID,
                        isHost: isHost,
                        totalRounds: schedule.rounds,
                        theme: theme,
                        sendEvent: sendEvent,
                        onRegisterEventHandler: onRegisterEventHandler,
                        onNextGame: onNextGame
                    )
                    
                case .mimic:
                    MimicaGameContainer(
                        players: room.players,
                        localPlayerID: localPlayerID,
                        isHost: isHost,
                        totalRounds: schedule.rounds,
                        theme: theme,
                        sendEvent: sendEvent,
                        onRegisterEventHandler: onRegisterEventHandler,
                        onNextGame: onNextGame
                    )
                }
            }
            .id(schedule.id)
            .overlay(alignment: .topLeading) {
                Button {
                    showExitConfirmation = true
                } label: {
                    Text("Sair")
                        .font(.sourGummy(.callout))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 8)
                        .background(Color(.button))
                        .clipShape(Capsule())
                }
                .padding(.leading, 20)
                .padding(.top, 8)
            }
            .alert("Tem certeza que deseja sair?", isPresented: $showExitConfirmation) {
                Button("Cancelar", role: .cancel) {}
                Button("Sair", role: .destructive) {
                    onExitSession()
                }
            }
            
        case .playing, .finished:
            PlayAgainView(
                isHost: isHost,
                onPlayAgain: onPlayAgain,
                onExitSession: onExitSession
            )
        }
    }
}

private struct ImpostorGameContainer: View {
    @State private var viewModel: ImpostorViewModel
    let onRegisterEventHandler: (@escaping (Data) -> Void) -> Void
    let onExitSession: () -> Void
    
    init(
        players: [Player],
        localPlayerID: UUID,
        isHost: Bool,
        totalRounds: Int,
        theme: WordTheme,
        sendEvent: @escaping @Sendable (Data) async throws -> Void,
        onRegisterEventHandler: @escaping (@escaping (Data) -> Void) -> Void,
        onNextGame: @escaping () -> Void,
        onExitSession: @escaping () -> Void
    ) {
        _viewModel = State(
            initialValue: ImpostorViewModel(
                players: players,
                localPlayerID: localPlayerID,
                isHost: isHost,
                totalRounds: totalRounds,
                theme: theme,
                sendEvent: sendEvent,
                onFinishGame: onNextGame
            )
        )
        self.onRegisterEventHandler = onRegisterEventHandler
        self.onExitSession = onExitSession
    }
    
    var body: some View {
        ImpostorView(viewModel: viewModel, onExitSession: onExitSession)
            .onAppear {
                onRegisterEventHandler { data in
                    viewModel.handleReceivedEvent(data)
                }
            }
    }
}

private struct QuemSouEuGameContainer: View {
    @State private var viewModel: QuemSouEuViewModel
    let onRegisterEventHandler: (@escaping (Data) -> Void) -> Void
    
    init(
        players: [Player],
        localPlayerID: UUID,
        isHost: Bool,
        totalRounds: Int,
        theme: WordTheme,
        sendEvent: @escaping @Sendable (Data) async throws -> Void,
        onRegisterEventHandler: @escaping (@escaping (Data) -> Void) -> Void,
        onNextGame: @escaping () -> Void
    ) {
        _viewModel = State(
            initialValue: QuemSouEuViewModel(
                players: players,
                localPlayerID: localPlayerID,
                isHost: isHost,
                totalRounds: totalRounds,
                theme: theme,
                sendEvent: sendEvent,
                onFinishGame: onNextGame
            )
        )
        self.onRegisterEventHandler = onRegisterEventHandler
    }
    
    var body: some View {
        QuemSouEuView(viewModel: viewModel)
            .onAppear {
                onRegisterEventHandler { data in
                    viewModel.handleReceivedEvent(data)
                }
            }
    }
}

private struct MimicaGameContainer: View {
    @State private var viewModel: MimicaViewModel
    let onRegisterEventHandler: (@escaping (Data) -> Void) -> Void
    
    init(
        players: [Player],
        localPlayerID: UUID,
        isHost: Bool,
        totalRounds: Int,
        theme: WordTheme,
        sendEvent: @escaping @Sendable (Data) async throws -> Void,
        onRegisterEventHandler: @escaping (@escaping (Data) -> Void) -> Void,
        onNextGame: @escaping () -> Void
    ) {
        _viewModel = State(
            initialValue: MimicaViewModel(
                players: players,
                localPlayerID: localPlayerID,
                isHost: isHost,
                totalRounds: totalRounds,
                theme: theme,
                sendEvent: sendEvent,
                onFinishGame: onNextGame
            )
        )
        self.onRegisterEventHandler = onRegisterEventHandler
    }
    
    var body: some View {
        MimicaView(viewModel: viewModel)
            .onAppear {
                onRegisterEventHandler { data in
                    viewModel.handleReceivedEvent(data)
                }
            }
    }
}
