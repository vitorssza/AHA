//
//  HomeView.swift
//  AHA
//
//  Created by Vitor Silva Souza on 02/12/26.
//

import SwiftUI

struct HomeView: View {
    
    @State private var coordinator = CoordinatorPath()
    @State private var username: String = ""
    
    var body: some View {
        NavigationStack(path: $coordinator.path){
            VStack(spacing: 16) {
                Text("AHA!")
                    .font(.custom("LuckiestGuy-Regular", size: 64))
                    .foregroundStyle(.black)
                
                Text("Escolha o seu personagem e nome")
                    .font(.sourGummy(.headline))
                    .foregroundStyle(.black)
                    .frame(width: 200)
                    .multilineTextAlignment(.center)
                
                AvatarUser(username: $username)
                
                Button("Criar sala") {
                    coordinator.push(.createRoom)
                }
                .buttonStyle(.bordered)
                
                Button("Entrar na sala") {
                    print("Entra na sala")
                }
                .buttonStyle(.bordered)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background {
                Image("TelaInicial")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        print("Catalogo")
                    } label: {
                        Image(systemName: "gamecontroller.fill")
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.pink)
                }
            }
            
            .navigationDestination(for: AppRouter.self) { route in
                switch route {
                case .createRoom:
                    HostRoomSettingView(
                        username: username,
                        playerCount: 8,
                        isEnabled: false,
                        onStartGame: {},
                        action: {}
                    )

                case .home:
                    HomeView()

                case .searchRoom:
                    GuestLobbyView()
                }
            }
            
        }.environment(coordinator)
    }
}

#Preview {
    HomeView()
}
