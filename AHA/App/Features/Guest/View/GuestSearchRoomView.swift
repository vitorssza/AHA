//
//  GuestSearchRoomView.swift
//  AHA
//
//  Created by Juan Gabriel Borsacchi Marques on 03/12/26.
//

import Network
import SwiftUI

/// The guest’s list of advertised rooms, with actions to refresh discovery and join a host.
struct GuestSearchRoomView: View {
    @Environment(CoordinatorPath.self) private var coordinator
    
    let playerName: String
    let selectedIcon: ProfileIcon
    
    @State var viewModel = GuestViewModel()
    var autoStartBrowsing: Bool = true
    
    var body: some View {
        ZStack {
            Color("BackgroundColor")
                .noise(opacity: 0.1)
                .ignoresSafeArea()
            
            
            VStack(spacing: 24) {
                // Topo: botão voltar + título
                VStack(alignment: .center, spacing: 16) {
                    Text("Salas")
                        .font(.sourGummy(.title2))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 4)
                        .overlay(alignment: .topLeading) {
                            Button {
                                viewModel.stopSearching()
                                coordinator.pop()
                            } label: {
                                Image(systemName: "chevron.left")
                                    .font(.headline)
                                    .foregroundStyle(.white)
                                    .frame(width: 40, height: 40)
                                    .background(.white.opacity(0.15))
                                    .clipShape(Circle())
                            }
                        }
                        .overlay(alignment: .topTrailing) {
                            Button {
                                viewModel.refreshSearch()
                            } label: {
                                Image(systemName: "arrow.clockwise")
                                    .font(.headline)
                                    .foregroundStyle(.white)
                                    .frame(width: 40, height: 40)
                                    .background(.white.opacity(0.15))
                                    .clipShape(Circle())
                            }
                        }
                }
                .padding(.top, 8)
                
                // Lista de salas encontradas pelo Bonjour
                ScrollView {
                    if viewModel.discoveredRooms.isEmpty {
                        VStack(spacing: 12) {
                            ProgressView()
                                .tint(.white)
                            Text("Procurando salas próximas...")
                                .font(.sourGummy(.callout))
                                .foregroundStyle(.white.opacity(0.7))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 120)
                    } else {
                        VStack(spacing: 12) {
                            ForEach(viewModel.discoveredRooms) { discovered in
                                ListRoom(
                                    roomName: discovered.name,
                                    icon: ProfileIcon(rawValue: discovered.hostIconRaw ?? "") ?? .dog,
                                    backgroundColor: RoomColor(rawValue: discovered.hostColorRaw ?? "")?.color ?? .gray,
                                    onJoin: {
                                        viewModel.joinRoom(
                                            discovered,
                                            playerName: playerName,
                                            icon: selectedIcon
                                        )
                                    }
                                )
                            }
                        }
                    }
                }
                .refreshable {
                    viewModel.refreshSearch()
                }
            }
            .padding(.horizontal, 20)
        }
        .navigationBarBackButtonHidden(true)
        .onAppear {
            if autoStartBrowsing {
                viewModel.startSearching()
            }
        }
        .onDisappear {
            if !viewModel.isInRoom {
                viewModel.stopSearching()
            }
        }
        .fullScreenCover(isPresented: Binding(
            get: { viewModel.isInRoom },
            set: { isPresented in
                if !isPresented { viewModel.leaveRoom() }
            }
        )) {
            GuestLobbyView(viewModel: viewModel)
                .environment(coordinator)
        }
        .onChange(of: viewModel.isInRoom) {
            wasInRoom, isInRoom in
            if wasInRoom && !isInRoom && autoStartBrowsing {
                viewModel.startSearching()
            }
        }
    }
}

#Preview("Busca de Salas") {
    let mockRooms: [DiscoveredRoom] = [
        DiscoveredRoom(endpoint: .service(
            name: "Pedro Teruel",
            type: NetworkConfiguration.bonjourServiceType,
            domain: NetworkConfiguration.bonjourDomain,
            interface: nil
        )),
        DiscoveredRoom(endpoint: .service(
            name: "Juan",
            type: NetworkConfiguration.bonjourServiceType,
            domain: NetworkConfiguration.bonjourDomain,
            interface: nil
        ))
    ]
    
    let vm = GuestViewModel(discoveredRooms: mockRooms)
    return GuestSearchRoomView(
        playerName: "Juan",
        selectedIcon: .dog,
        viewModel: vm,
        autoStartBrowsing: false
    )
    .environment(CoordinatorPath())
}
