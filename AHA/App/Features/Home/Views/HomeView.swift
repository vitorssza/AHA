//
//  HomeView.swift
//  AHA
//
//  Created by Vitor Silva Souza on 02/12/26.
//

import SwiftUI

struct HomeView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Text("AHA!")
                    .font(.custom("LuckiestGuy-Regular", size: 64))
                    .foregroundStyle(.black)
                
                Text("Escolha o seu personagem e nome")
                    .font(.sourGummy(.headline))
                    .foregroundStyle(.black)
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
        }
    }
}

#Preview {
    HomeView()
}
