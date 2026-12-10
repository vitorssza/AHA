//
//  HomeView.swift
//  AHA
//
//  Created by Vitor Silva Souza on 02/12/26.
//

import SwiftUI

/// The entry screen for choosing a profile, browsing the catalog, hosting a room, or finding a host.
struct HomeView: View {
    
    @State private var coordinator = CoordinatorPath()
    @State private var username: String = ""
    @State private var selectedIcon: ProfileIcon = .dog
    @State private var isKeyboardVisible: Bool = false
    
    var body: some View {
        NavigationStack(path: $coordinator.path){
            VStack(spacing: 16) {
                Text("AHA!")
                    .font(.custom("LuckiestGuy-Regular", size: 64))
                    .foregroundStyle(.black)
                
                VStack(spacing: -4) {
                    Text("Escolha o seu")
                    Text("personagem e nome")
                }
                .font(.sourGummy(.headline))
                .foregroundStyle(.black)
                .frame(width: 200)
                .multilineTextAlignment(.center)
                
                AvatarUser(username: $username, selectedIcon: $selectedIcon)
                    .offset(y: isKeyboardVisible ? -60 : 0)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
            .onTapGesture {
                UIApplication.shared.sendAction(
                    #selector(UIResponder.resignFirstResponder),
                    to: nil,
                    from: nil,
                    for: nil
                )
            }
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 16) {
                    CustomButton(
                        title: "Criar Sala",
                        backgroundColor: Color("colorButtonPrimary"),
                        foregroundColor: .white,
                        fontStyle: .title3,
                        isFullWidth: true,
                        action: { coordinator.push(.createRoom) }
                    )
                    CustomButton(
                        title: "Entrar na Sala",
                        backgroundColor: .white,
                        foregroundColor: .black,
                        fontStyle: .title3,
                        isFullWidth: true,
                        action: { coordinator.push(.searchRoom) }
                    )
                }
                .padding(.horizontal, 85)
                .padding(.bottom, 24)
            }
            .ignoresSafeArea(.keyboard, edges: .bottom)
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in
                withAnimation(.easeOut(duration: 0.25)) {
                    isKeyboardVisible = true
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
                withAnimation(.easeOut(duration: 0.25)) {
                    isKeyboardVisible = false
                }
            }
            .background {
                Image("BackgroundHomeView")
                    .resizable()
                    .scaledToFill()
                    .noise(opacity: 0.12)
                    .ignoresSafeArea()
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        coordinator.push(.catalog)
                    } label: {
                        Image(systemName: "gamecontroller.fill")
                            .font(.subheadline)
                            .foregroundStyle(.white)
                            .frame(width: 44, height: 44)
                            .background(Color.colorButtonPrimary)
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                }
                .sharedBackgroundVisibility(.hidden)
            }
            
            .navigationDestination(for: AppRouter.self) { route in
                switch route {
                    
                case .createRoom:
                    HostRoomSettingView(
                        username: username,
                        selectedIcon: selectedIcon
                    )
                    
                case .searchRoom:
                    GuestSearchRoomView(
                        playerName: username,
                        selectedIcon: selectedIcon
                    )
                    
                case .catalog:
                    CatalogView()
                    
                case .catalogGame(let game):
                    CatalogGameView(game: game)
                    
                }
            }
            
        }.environment(coordinator)
    }
}

#Preview {
    HomeView()
}
