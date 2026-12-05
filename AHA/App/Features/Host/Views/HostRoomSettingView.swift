//
//  HostRoomSettingView.swift
//  AHA
//
//  Created by Pedro Henrique Hossaka Teruel on 30/11/26.
//

import SwiftUI

struct HostRoomSettingView: View {
    
    private struct EditingSlot: Identifiable {
        let id: Int
    }
    
    @Environment(CoordinatorPath.self) private var coordinator
    
    @State private var viewModel: HostViewModel
    @State private var selectedTab: RoomTab = .configure
    @State private var editingSlot: EditingSlot?
    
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
    
    var body: some View{
        ZStack{
            Color("BackgroundColor").noise(opacity: 0.1)
                .ignoresSafeArea()
            
            VStack(spacing: 30){
                Text(viewModel.room.roomName)
                    .font(.sourGummy(.largeTitle))
                    .padding(.top, 50)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .overlay(alignment: .topLeading) {
                        Button {
                            viewModel.closeRoom()
                            coordinator.pop()
                        } label: {
                            Text("Sair")
                                .padding(.horizontal, 18)
                                .padding(.vertical, 10)
                                .font(.sourGummy(.title2))
                                .foregroundStyle(.white)
                                .background(
                                    Color(.button)
                                )
                                .clipShape(Capsule())
                        }.buttonStyle(.plain)
                    }
                
                RoomSegmentedControl(
                    selectedTab: $selectedTab
                )
                if selectedTab == .configure{
                    
                    Text("Crie sua sequência de jogos")
                        .font(.sourGummy(.title3))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                        .padding()
                    
                    HStack(spacing: 12){
                        ForEach(0..<3, id: \.self) { index in
                            let scheduled = viewModel.schedule.indices.contains(index)
                            ? viewModel.schedule[index]
                            : nil
                            
                            GameSlotCard(num: index + 1,
                            scheduledGame: scheduled
                            ){
                                editingSlot = EditingSlot(id: index)
                            }
                        }
                    }
                } else {
                    Text("Jogadores da sala")
                        .font(.sourGummy(.title3))
                        .foregroundStyle(.white)
                        .padding()
                    
                    CardArrangement(
                        isInRoom: true,
                        selectedIcon: .constant(.bunny),
                        players: viewModel.players)
                }
                
                Spacer()
                
                VStack(spacing: 32) {
                    Text("\(viewModel.playerCount) jogadores na sala")
                        .font(.sourGummy(.title3))
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                    
                    CustomButton(
                        title: "Iniciar jogo",
                        backgroundColor: Color(white: 0.18),
                        foregroundColor: .white,
                        fontStyle: .title3,
                        isFullWidth: false
                    ) {}
                        .disabled(true)
                }
            }
            .padding(.horizontal, 28)
            .padding(.top, 12)
            .padding(.bottom, 24)
        }
        .navigationBarBackButtonHidden(true)
        .onAppear {
            if autoStartHosting {
                viewModel.startRoom()
            }
        }
        .sheet(item: $editingSlot) { slot in
            
            let currentSchedule = viewModel.schedule.indices.contains(slot.id)
            ? viewModel.schedule[slot.id]
            : nil
            
            ScheduleSheetView(existingSchedule: currentSchedule) { newSchedule in
                viewModel.setGame(newSchedule, at: slot.id)
            }
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
            .preferredColorScheme(.dark)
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

