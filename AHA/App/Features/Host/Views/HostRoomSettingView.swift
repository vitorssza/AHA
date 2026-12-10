//
//  HostRoomSettingView.swift
//  AHA
//
//  Created by Pedro Henrique Hossaka Teruel on 30/11/26.
//

import SwiftUI

/// The host’s lobby for reviewing players, configuring scheduled games, and starting the session.
struct HostRoomSettingView: View {
    
    /// The schedule position selected for editing in the host’s lobby.
    private struct EditingSlot: Identifiable {
        let id: Int
    }
    
    @Environment(CoordinatorPath.self) private var coordinator
    
    @State private var viewModel: HostViewModel
    @State private var selectedTab: RoomTab = .configure
    @State private var editingSlot: EditingSlot?
    @State private var showExitConfirmation: Bool = false
    
    var autoStartHosting: Bool = true
    
    init(
        username: String,
        selectedIcon: ProfileIcon,
        viewModel: HostViewModel? = nil,
        autoStartHosting: Bool = true
    ) {
        self._viewModel = State(
            initialValue: viewModel ?? HostViewModel(
                hostName: username,
                hostIcon: selectedIcon)
        )
        self.autoStartHosting = autoStartHosting
    }
    
    var body: some View {
        ZStack {
            Color("colorBackground").noise(opacity: 0.1)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    if selectedTab == .configure {
                        Text("Crie sua sequência de jogos")
                            .font(.callout)
                            .foregroundStyle(.white)
                            .multilineTextAlignment(.center)
                            .padding(.vertical, 16)
                        
                        HStack(spacing: 12) {
                            ForEach(0..<3, id: \.self) { index in
                                let scheduled = viewModel.schedule.indices.contains(index)
                                ? viewModel.schedule[index]
                                : nil
                                
                                GameSlotCard(
                                    num: index + 1,
                                    scheduledGame: scheduled
                                ) {
                                    editingSlot = EditingSlot(id: index)
                                }
                            }
                        }
                    } else {
                        Text("Jogadores da sala")
                            .font(.sourGummy(.title3))
                            .foregroundStyle(.white)
                            .padding(.top, 8)
                        
                        CardArrangement(
                            isInRoom: true,
                            selectedIcon: .constant(.bunny),
                            players: viewModel.players
                        )
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 28)
                .padding(.bottom, 12)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicators(.hidden)
        }
        .safeAreaInset(edge: .top) {
            VStack(spacing: 20) {
                Text(viewModel.room.roomName)
                    .font(.sourGummy(.largeTitle))
                    .padding(.top, 50)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .overlay(alignment: .topLeading) {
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
                    }
                
                RoomSegmentedControl(selectedTab: $selectedTab)
            }
            .padding(.horizontal, 28)
            .padding(.vertical, 12)
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 12) {
                if viewModel.playerCount < viewModel.minPlayers {
                    Text("Mínimo de \(viewModel.minPlayers) jogadores para iniciar")
                        .font(.callout)
                } else if viewModel.schedule.isEmpty {
                    Text("Adicione pelo menos 1 jogo")
                        .font(.callout)
                }
                
                Text("\(viewModel.playerCount) Jogadores")
                    .font(.sourGummy(.title3))
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                
                let canStart = viewModel.canStartSession
                
                CustomButton(
                    title: "Iniciar jogo",
                    backgroundColor: canStart ? Color(.colorButtonPrimary) : Color(white: 0.18),
                    foregroundColor: .white,
                    fontStyle: .title3,
                    isFullWidth: true
                ) {
                    viewModel.startSession()
                }
                .padding(.horizontal, 85)
                .disabled(!canStart)
                .padding(.top, 8)
            }
            .padding(.horizontal, 28)
            .padding(.bottom, 24)
        }
        .navigationBarBackButtonHidden(true)
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = true
            if autoStartHosting {
                viewModel.startRoom()
            }
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
        }
        .alert("Tem certeza que deseja sair?", isPresented: $showExitConfirmation) {
            Button("Cancelar", role: .cancel) {}
            Button("Sair", role: .destructive) {
                viewModel.closeRoom()
                coordinator.pop()
            }
        }
        .sheet(item: $editingSlot) { slot in
            let currentSchedule = viewModel.schedule.indices.contains(slot.id)
            ? viewModel.schedule[slot.id]
            : nil
            
            ScheduleSheetView(
                existingSchedule: currentSchedule,
                onAdd: { newSchedule in
                    viewModel.setGame(newSchedule, at: slot.id)
                },
                onDelete: {
                    viewModel.removeGame(at: slot.id)
                }
            )
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
            .preferredColorScheme(.dark)
        }
        .fullScreenCover(isPresented: Binding(
            get: { viewModel.isSessionActive },
            set: { _ in }
        )) {
            GameSessionView(
                room: viewModel.room,
                localPlayerID: viewModel.hostID,
                isHost: true,
                sendEvent: { data in
                    await viewModel.sendGameEvent(data)
                },
                onRegisterEventHandler: { handler in
                    viewModel.onGameEvent = handler
                },
                onNextGame: {
                    viewModel.advanceToNextGame()
                },
                onPlayAgain: {
                    viewModel.playAgain()
                },
                onExitSession: {
                    viewModel.closeRoom()
                    coordinator.popToRoot()
                }
            )
            .environment(coordinator)
        }
    }
}

#Preview {
    HostRoomSettingView(
        username: "Pedro Teruel",
        selectedIcon: .dog,
        autoStartHosting: false
    )
    .environment(CoordinatorPath())
}
