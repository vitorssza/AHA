//
//  RoomSettingView.swift
//  AHA
//
//  Created by Pedro Henrique Hossaka Teruel on 30/11/26.
//

import SwiftUI

struct HostRoomSettingView: View {

    @State private var selectedTab: RoomTab = .configure
    let username: String
    let playerCount: Int
    var isEnabled: Bool = false
    
    var onStartGame: () -> Void
    let action: () -> Void

    var body: some View{

        ZStack{
            Color("BackgroundColor").noise(opacity: 0.1)
                .ignoresSafeArea()

            VStack(spacing: 30){
                Text("Sala de(a)\n\(username)")
                    .font(.sourGummy(.largeTitle))
                    .padding(.top, 50)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .overlay(alignment: .topLeading) {
                        Button(action: action) {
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

                    Text("Adicione a sua\nsequência de jogos")
                        .font(.title3)
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)

                    HStack(spacing: 12){
                        ForEach(1...3, id: \.self){ num in

                            GameSlotCard(num: num){
                            }
                        }
                    }
                } else{

                    Text("Jogadores da sala")
                        .font(.sourGummy(.title3))
                        .foregroundStyle(.white)
                }

                Spacer()
                
                VStack(spacing: 32){
                    Text("\(playerCount) jogadores na sala")
                        .font(.sourGummy(.title3))
                        .fontWeight(.bold)
                        .foregroundStyle(.white)

                    CustomButton(
                        title: "Iniciar jogo",
                        backgroundColor: isEnabled
                        ? Color(.button)
                            : Color(white: 0.18),
                        foregroundColor: .white,
                        fontStyle: .title3,
                        isFullWidth: false
                    ){
                        onStartGame()
                    }
                    .disabled(!isEnabled)
                }
            }
            .padding(.horizontal, 28)
            .padding(.top, 12)
            .padding(.bottom, 24)
        }
    }
}

#Preview {
    HostRoomSettingView(
        username: "Pedro Teruel",
        playerCount: 8,
        isEnabled: false,
        onStartGame: {},
        action: {}
    )
}

