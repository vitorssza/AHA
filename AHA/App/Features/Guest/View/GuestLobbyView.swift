//
//  GuestView.swift
//  AHA
//
//  Created by Vitor Silva Souza on 02/12/26.
//

import SwiftUI

/// The waiting room where guests see the roster, leave the room, or enter the session started by the host.
struct GuestLobbyView: View {
    @Environment(CoordinatorPath.self) private var coordinator
    @Environment(\.scenePhase) private var scenePhase
    @State private var showExitConfirmation: Bool = false
    var viewModel: GuestViewModel

    private var players: [Player] {
        viewModel.room?.players ?? []
    }

    var body: some View {
        ZStack {
            Color("colorBackground")
                .noise(opacity: 0.1)
                .ignoresSafeArea()

            VStack(spacing: 16) {
                ZStack(alignment: .topLeading) {
                    Button {
                        showExitConfirmation = true
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(width: 40, height: 40)
                            .background(.white.opacity(0.15))
                            .clipShape(Circle())
                    }

                    VStack(spacing: 6) {
                        Text(viewModel.room?.roomName ?? "Sala")
                            .font(.sourGummy(.title))
                            .foregroundStyle(.white)
                            .multilineTextAlignment(.center)
                            .padding(.top, 52)

                        Text("\(players.count) jogadores")
                            .font(.sourGummy(.subheadline))
                            .foregroundStyle(.white.opacity(0.8))
                    }
                    .frame(maxWidth: .infinity)
                }
                .padding(.top, 8)

                Spacer()

                CardArrangement(
                    isInRoom: true,
                    selectedIcon: .constant(.dog),
                    players: players
                )

                Spacer()

                Text("Aguarde o Host iniciar o jogo...")
                    .font(.sourGummy(.callout))
                    .foregroundStyle(.white.opacity(0.8))
                    .padding(.bottom, 16)
            }
            .padding(.horizontal, 20)
            .frame(maxWidth: .infinity)
        }
        .navigationBarBackButtonHidden(true)
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = true
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                viewModel.reconnectIfNeeded()
            }
        }
        .onChange(of: viewModel.isInRoom) { _, inRoom in
            if !inRoom {
                coordinator.pop()
            }
        }
        .alert("Tem certeza que deseja sair?", isPresented: $showExitConfirmation) {
            Button("Cancelar", role: .cancel) {}
            Button("Sair", role: .destructive) {
                viewModel.leaveRoom()
            }
        }
        .fullScreenCover(isPresented: Binding(
            get: { viewModel.isSessionActive },
            set: { _ in }
        )) {
            if let room = viewModel.room, let localID = viewModel.localPlayerID {
                GameSessionView(
                    room: room,
                    localPlayerID: localID,
                    isHost: false,
                    isReconnecting: viewModel.connectionState != .ready,
                    sendEvent: { data in
                        try await viewModel.sendGameEvent(data)
                    },
                    onRegisterEventHandler: { handler in
                        viewModel.onGameEvent = handler
                    },
                    onRegisterReconnectHandler: { handler in
                        viewModel.onReconnected = handler
                    },
                    onNextGame: {},
                    onExitSession: {
                        viewModel.leaveRoom()
                        coordinator.popToRoot()
                    },
                    onSceneBecameActive: {
                        viewModel.reconnectIfNeeded()
                    }
                )
                .environment(coordinator)
            }
        }
    }
}

#Preview("Sala de Espera (8 Jogadores)") {
    let mockRoom = Room(
        roomName: "Sala de(a)\nPedro Teruel",
        players: [
            Player(name: "Jogador 1", avatarSymbol: ProfileIcon.dog.rawValue, isHost: true, assignedColor: .playerYellow),
            Player(name: "Jogador 2", avatarSymbol: ProfileIcon.pigeon.rawValue, assignedColor: .playerTeal),
            Player(name: "Jogador 3", avatarSymbol: ProfileIcon.elephant.rawValue, assignedColor: .playerSkyBlue),
            Player(name: "Jogador 4", avatarSymbol: ProfileIcon.raven.rawValue, assignedColor: .playerPurple),
            Player(name: "Jogador 5", avatarSymbol: ProfileIcon.aligator.rawValue, assignedColor: .playerGreen),
            Player(name: "Jogador 6", avatarSymbol: ProfileIcon.bunny.rawValue, assignedColor: .playerPink),
            Player(name: "Jogador 7", avatarSymbol: ProfileIcon.dog.rawValue, assignedColor: .playerCoral),
            Player(name: "Jogador 8", avatarSymbol: ProfileIcon.raven.rawValue, assignedColor: .playerOrange)
        ]
    )

    let vm = GuestViewModel(room: mockRoom)
    return GuestLobbyView(viewModel: vm)
        .environment(CoordinatorPath())
}
