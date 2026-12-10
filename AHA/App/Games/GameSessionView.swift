//
//  GameSessionView.swift
//  AHA
//
//  Created by Juan Gabriel Borsacchi Marques on 07/12/26.
//

import SwiftUI

/// The session screen that presents the scheduled game for the current room phase and exposes rules, connection status, and exit controls.
struct GameSessionView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var showExitConfirmation: Bool = false
    @State private var showRules: Bool = false
    @State private var isShowingTutorial: Bool = true
    
    let room: Room
    let localPlayerID: UUID
    let isHost: Bool
    let isReconnecting: Bool
    let sendEvent: @Sendable (Data) async throws -> Void
    let onRegisterEventHandler: (@escaping (Data) -> Void) -> Void
    let onRegisterReconnectHandler: (@escaping () -> Void) -> Void
    let onNextGame: () -> Void
    let onPlayAgain: () -> Void
    let onExitSession: () -> Void
    let onSceneBecameActive: () -> Void
    
    init(
        room: Room = Room(roomName: ""),
        localPlayerID: UUID = UUID(),
        isHost: Bool = false,
        isReconnecting: Bool = false,
        sendEvent: @escaping @Sendable (Data) async throws -> Void = { _ in },
        onRegisterEventHandler: @escaping (@escaping (Data) -> Void) -> Void = { _ in },
        onRegisterReconnectHandler: @escaping (@escaping () -> Void) -> Void = { _ in },
        onNextGame: @escaping () -> Void = {},
        onPlayAgain: @escaping () -> Void = {},
        onExitSession: @escaping () -> Void = {},
        onSceneBecameActive: @escaping () -> Void = {}
    ) {
        self.room = room
        self.localPlayerID = localPlayerID
        self.isHost = isHost
        self.isReconnecting = isReconnecting
        self.sendEvent = sendEvent
        self.onRegisterEventHandler = onRegisterEventHandler
        self.onRegisterReconnectHandler = onRegisterReconnectHandler
        self.onNextGame = onNextGame
        self.onPlayAgain = onPlayAgain
        self.onExitSession = onExitSession
        self.onSceneBecameActive = onSceneBecameActive
    }
    
    private var connectionBannerText: String? {
        if !isHost && isReconnecting {
            return "Reconectando..."
        }
        let disconnectedNames = room.players
            .filter { room.disconnectedPlayerIDs.contains($0.id) }
            .map(\.name)
        guard !disconnectedNames.isEmpty else { return nil }
        return "Aguardando \(disconnectedNames.joined(separator: ", "))..."
    }
    
    var body: some View {
        Group {
            switch room.phase {
            case .lobby:
                ZStack {
                    Color("colorBackground")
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
                            onRegisterReconnectHandler: onRegisterReconnectHandler,
                            onNextGame: onNextGame,
                            onExitSession: onExitSession,
                            onTutorialVisibilityChanged: { isShowingTutorial = $0 }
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
                            onRegisterReconnectHandler: onRegisterReconnectHandler,
                            onNextGame: onNextGame,
                            onTutorialVisibilityChanged: { isShowingTutorial = $0 }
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
                            onRegisterReconnectHandler: onRegisterReconnectHandler,
                            onNextGame: onNextGame,
                            onTutorialVisibilityChanged: { isShowingTutorial = $0 }
                        )
                    }
                }
                .id(schedule.id)
                .onChange(of: schedule.id) { _, _ in
                    isShowingTutorial = true
                }
                .overlay(alignment: .topLeading) {
                    if !isShowingTutorial {
                        Button {
                            showExitConfirmation = true
                        } label: {
                            Text("Sair")
                                .font(.sourGummy(.callout))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 18)
                                .padding(.vertical, 8)
                                .background(Color(.colorButtonPrimary))
                                .clipShape(Capsule())
                        }
                        .padding(.leading, 20)
                        .padding(.top, 8)
                    }
                }
                .overlay(alignment: .topTrailing) {
                    if !isShowingTutorial {
                        Button {
                            showRules = true
                        } label: {
                            Image(systemName: "questionmark")
                                .font(.sourGummy(.callout))
                                .fontWeight(.bold)
                                .foregroundStyle(.white)
                                .frame(width: 36, height: 36)
                                .background(Color(.colorButtonPrimary))
                                .clipShape(Circle())
                        }
                        .accessibilityLabel("Regras")
                        .padding(.trailing, 20)
                        .padding(.top, 8)
                    }
                }
                .sheet(isPresented: $showRules) {
                    CarouselTutorial(carousel: tutorialSteps(for: schedule.idGame)) {
                        showRules = false
                    }
                    .presentationDetents([.large])
                    .presentationDragIndicator(.visible)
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
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = true
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                onSceneBecameActive()
            }
        }
        .overlay(alignment: .top) {
            if let bannerText = connectionBannerText {
                Text(bannerText)
                    .font(.sourGummy(.caption))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(.black.opacity(0.75))
                    .clipShape(Capsule())
                    .padding(.top, 12)
            }
        }
    }
    
    private func tutorialSteps(for gameID: GameID) -> [TutorialGames] {
        switch gameID {
        case .impostor:
            return ImpostorModel.tutorialSteps
        case .whoAmI:
            return QuemSouModel.tutorialSteps
        case .mimic:
            return MimicaModel.tutorialSteps
        }
    }
}

/// Connects the current room roster and event callbacks to one Impostor game instance.
private struct ImpostorGameContainer: View {
    @State private var viewModel: ImpostorViewModel
    let players: [Player]
    let onRegisterEventHandler: (@escaping (Data) -> Void) -> Void
    let onRegisterReconnectHandler: (@escaping () -> Void) -> Void
    let onExitSession: () -> Void
    let onTutorialVisibilityChanged: (Bool) -> Void
    
    init(
        players: [Player],
        localPlayerID: UUID,
        isHost: Bool,
        totalRounds: Int,
        theme: WordTheme,
        sendEvent: @escaping @Sendable (Data) async throws -> Void,
        onRegisterEventHandler: @escaping (@escaping (Data) -> Void) -> Void,
        onRegisterReconnectHandler: @escaping (@escaping () -> Void) -> Void,
        onNextGame: @escaping () -> Void,
        onExitSession: @escaping () -> Void,
        onTutorialVisibilityChanged: @escaping (Bool) -> Void
    ) {
        self.players = players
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
        self.onRegisterReconnectHandler = onRegisterReconnectHandler
        self.onExitSession = onExitSession
        self.onTutorialVisibilityChanged = onTutorialVisibilityChanged
    }
    
    var body: some View {
        ImpostorView(
            viewModel: viewModel,
            onExitSession: onExitSession,
            onTutorialVisibilityChanged: onTutorialVisibilityChanged
        )
        .onAppear {
            onRegisterEventHandler { data in
                viewModel.handleReceivedEvent(data)
            }
            onRegisterReconnectHandler {
                viewModel.requestState()
            }
        }
        .onChange(of: players) { _, newPlayers in
            viewModel.updatePlayers(newPlayers)
        }
    }
}

/// Connects the current room roster and event callbacks to one Who Am I game instance.
private struct QuemSouEuGameContainer: View {
    @State private var viewModel: QuemSouEuViewModel
    let players: [Player]
    let onRegisterEventHandler: (@escaping (Data) -> Void) -> Void
    let onRegisterReconnectHandler: (@escaping () -> Void) -> Void
    let onTutorialVisibilityChanged: (Bool) -> Void
    
    init(
        players: [Player],
        localPlayerID: UUID,
        isHost: Bool,
        totalRounds: Int,
        theme: WordTheme,
        sendEvent: @escaping @Sendable (Data) async throws -> Void,
        onRegisterEventHandler: @escaping (@escaping (Data) -> Void) -> Void,
        onRegisterReconnectHandler: @escaping (@escaping () -> Void) -> Void,
        onNextGame: @escaping () -> Void,
        onTutorialVisibilityChanged: @escaping (Bool) -> Void
    ) {
        self.players = players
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
        self.onRegisterReconnectHandler = onRegisterReconnectHandler
        self.onTutorialVisibilityChanged = onTutorialVisibilityChanged
    }
    
    var body: some View {
        QuemSouEuView(
            viewModel: viewModel,
            onTutorialVisibilityChanged: onTutorialVisibilityChanged
        )
        .onAppear {
            onRegisterEventHandler { data in
                viewModel.handleReceivedEvent(data)
            }
            onRegisterReconnectHandler {
                viewModel.requestState()
            }
        }
        .onChange(of: players) { _, newPlayers in
            viewModel.updatePlayers(newPlayers)
        }
    }
}

/// Connects the current room roster and event callbacks to one charades game instance.
private struct MimicaGameContainer: View {
    @State private var viewModel: MimicaViewModel
    let players: [Player]
    let onRegisterEventHandler: (@escaping (Data) -> Void) -> Void
    let onRegisterReconnectHandler: (@escaping () -> Void) -> Void
    let onTutorialVisibilityChanged: (Bool) -> Void
    
    init(
        players: [Player],
        localPlayerID: UUID,
        isHost: Bool,
        totalRounds: Int,
        theme: WordTheme,
        sendEvent: @escaping @Sendable (Data) async throws -> Void,
        onRegisterEventHandler: @escaping (@escaping (Data) -> Void) -> Void,
        onRegisterReconnectHandler: @escaping (@escaping () -> Void) -> Void,
        onNextGame: @escaping () -> Void,
        onTutorialVisibilityChanged: @escaping (Bool) -> Void
    ) {
        self.players = players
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
        self.onRegisterReconnectHandler = onRegisterReconnectHandler
        self.onTutorialVisibilityChanged = onTutorialVisibilityChanged
    }
    
    var body: some View {
        MimicaView(
            viewModel: viewModel,
            onTutorialVisibilityChanged: onTutorialVisibilityChanged
        )
        .onAppear {
            onRegisterEventHandler { data in
                viewModel.handleReceivedEvent(data)
            }
            onRegisterReconnectHandler {
                viewModel.requestState()
            }
        }
        .onChange(of: players) { _, newPlayers in
            viewModel.updatePlayers(newPlayers)
        }
    }
}
