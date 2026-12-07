//
//  CatalogView.swift
//  AHA
//
//  Created by Pedro Henrique Hossaka Teruel on 03/12/26.
//

import SwiftUI

struct CatalogView: View {
    
    @Environment(CoordinatorPath.self) private var coordinator
    
    var action: () -> Void
    
    var body: some View {
        
        ZStack{
            Color("BackgroundColor").noise(opacity: 0.1)
                .ignoresSafeArea()
            
            VStack(spacing: 40){
                Text("Catálogo")
                    .font(.sourGummy(.largeTitle))
                    .padding(.top, 10)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .overlay(alignment: .topLeading){
                        Button(action: action){
                            Image(systemName: "chevron.left")
                                .padding()
                                .font(.sourGummy(.title2))
                                .foregroundStyle(.white)
                                .fontWeight(.medium)
                                .background(
                                    Color(.darkGray)
                                )
                                .clipShape(Circle())
                        }.buttonStyle(.plain)
                    }
                
                VStack(spacing: 30){
                    GameCard(action: {
                        coordinator.push(.impostorGame)
                    },
                             gameType: "Jogo de Blefe",
                             gameName: "Impostor",
                             gameDescription: "Confie nas pistas. \nDeconfie dos outros.",
                             gameCardImg: "ImpostorCard",
                             backgroundColor: Color(.cardPink))
                    GameCard(action: {
                        coordinator.push(.whoamiGame)
                    },
                             gameType: "Jogo de advinha",
                             gameName: "Quem sou eu?",
                             gameDescription: "Descubra quem é você.",
                             gameCardImg: "WhoAmICard",
                             backgroundColor: Color(.cardPurple))
                    GameCard(action: {
                        coordinator.push(.mimicGame)
                    },
                             gameType: "Jogo de Advinha",
                             gameName: "Mimica",
                             gameDescription: "Descubra quem são as pessoas.",
                             gameCardImg: "MimicCard",
                             backgroundColor: Color(.cardBlue))
                }
                
                Spacer()
            }
            .padding(.horizontal)
            
        }
    }
}

#Preview {
    CatalogView(action: {})
        .environment(CoordinatorPath())
}
