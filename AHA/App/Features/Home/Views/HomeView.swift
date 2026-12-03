//
//  HomeView.swift
//  AHA
//
//  Created by Vitor Silva Souza on 02/12/26.
//

import SwiftUI

struct HomeView: View {
    
    @State private var username: String = ""
    @State private var coordinator = CoordinatorPath()
    
    var body: some View {
        NavigationStack(path: $coordinator.path){
            VStack(spacing: 16) {
                Text("AHA!")
                    .font(.custom("LuckiestGuy-Regular", size: 64))
                
                Text("Escolha o seu personagem e nome")
                    .font(.sourGummy(.headline))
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
            .navigationDestination(for: AppRouter.self){ route in
                switch route{
                case .createRoom:
                    HostRoomSettingView(
                        username: username,
                        playerCount: 8,
                        isEnabled: false,
                        onStartGame: {},
                        action: {}
                    )
                case .searchRoom:
                    GuestLobbyView()
                case .home:
                    HomeView()
                }
            }
           
        }
        .environment(coordinator)
    }
}

#Preview {
    HomeView()
}
