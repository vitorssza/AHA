//
//  GuestSearchRoomView.swift
//  AHA
//
//  Created by Juan Gabriel Borsacchi Marques on 03/12/26.
//


import SwiftUI

struct GuestSearchRoomView: View {
    @State var viewModel = GuestViewModel()
    @AppStorage("playerName") private var playerName: String = "Jogador"
    @AppStorage("selectedProfileIcon") private var selectedIconRaw: String = ProfileIcon.bunny.rawValue

    var onBack: () -> Void = {}
    var autoStartBrowsing: Bool = true

    private var selectedIcon: ProfileIcon {
        ProfileIcon(rawValue: selectedIconRaw) ?? .bunny
    }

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
                        .overlay(alignment: .topLeading){
                            Button(action: onBack) {
                                Image(systemName: "chevron.left")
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
                if viewModel.discoveredRooms.isEmpty {
                    Spacer()
                    ProgressView()
                        .tint(.white)
                    Text("Procurando salas próximas...")
                        .font(.sourGummy(.callout))
                        .foregroundStyle(.white.opacity(0.7))
                    Spacer()
                } else {
                    ScrollView {
                        VStack(spacing: 12) {
                            ForEach(viewModel.discoveredRooms) { discovered in
                                ListRoom(
                                    roomName: discovered.name,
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
            }
            .padding(.horizontal, 20)
        }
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
        // Quando o Host responder com .roomSnapshot, vai direto para a Sala de Espera
        .fullScreenCover(isPresented: Binding(
            get: { viewModel.isInRoom },
            set: { isPresented in
                if !isPresented { viewModel.leaveRoom() }
            }
        )) {
            GuestLobbyView(viewModel: viewModel)
        }
    }
}

import Network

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
    return GuestSearchRoomView(viewModel: vm, autoStartBrowsing: false)
}
