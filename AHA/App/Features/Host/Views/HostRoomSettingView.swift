//
//  RoomSettingView.swift
//  AHA
//
//  Created by Pedro Henrique Hossaka Teruel on 30/11/26.
//

import SwiftUI

struct HostRoomSettingView: View {

    @State private var selectedTab: RoomTab = .configure
    @State private var isEnabled: Bool = false

    var body: some View {

        ZStack {

            Color.black
                .ignoresSafeArea()

            VStack(spacing: 30) {
                
                #warning ("Receber valores da tela anterior!!")
                Text("Sala de \nPedro Teruel")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)

                RoomSegmentedControl(
                    selectedTab: $selectedTab
                )
                //.padding(.top, 20)
                
                Text("Adicione a sua \nsequencia de jogos")
                    .font(.title3)
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)

                Spacer()

                StartButton(isEnabled: isEnabled) {
                    print("Iniciar sessão")
                }

            }
            .padding(.horizontal, 32)
            .padding(.bottom, 24)
        }
    }
}

#Preview {
    HostRoomSettingView()
}
