//
//  HomeView.swift
//  AHA
//
//  Created by Vitor Silva Souza on 02/12/26.
//

import SwiftUI

struct HomeView: View {
    var body: some View {
        
        ZStack {
            Image("TelaInicial")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            
            VStack {
                Text("AHA!")
                    .font(.custom("LuckiestGuy-Regular", size: 64))
                
                Text("Escolha o seu personagem e nome")
                    .font(.sourGummy(.headline))
                    .frame(width: 200)
                    .multilineTextAlignment(.center)
                
                AvatarUser()
                
                Button("Criar sala") {
                    print("Criar sala")
                }
                .buttonStyle(.bordered)
                
                Button("Entrar na sala") {
                    print("Entra na sala")
                }
                .buttonStyle(.bordered)
            }
        }
    }
}

#Preview {
    HomeView()
}

