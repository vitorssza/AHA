//
//  CatalogView.swift
//  AHA
//
//  Created by Pedro Henrique Hossaka Teruel on 03/12/26.
//

import SwiftUI

struct CatalogView: View {
    
    @Environment(CoordinatorPath.self) private var coordinator
    
    var body: some View {
        
        ZStack{
            Color("BackgroundColor").noise(opacity: 0.1)
                .ignoresSafeArea()
            
            VStack(spacing: 60){
                Text("Catálogo")
                    .font(.sourGummy(.title3))
                    .padding(.top, 15)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .overlay(alignment: .topLeading){
                        Button(action: { coordinator.pop() }) {
                            Image(systemName: "chevron.left")
                                .padding()
                                .font(.sourGummy(.title2))
                                .foregroundStyle(.white)
                                .fontWeight(.medium)
                                .background(.white.opacity(0.15))
                                .clipShape(Circle())
                        }.buttonStyle(.plain)
                    }
                
                VStack(spacing: 30) {

                    ForEach(GameData.allGames, id: \.self) { game in

                        GameCard(
                            action: {
                                coordinator.push(.catalogGame(game))
                            },
                            gameType: game.gameType,
                            gameName: game.gameName,
                            gameDescription: game.gameDescription,
                            gameCardImg: game.gameCardImg,
                            backgroundColor: game.backgroundColor
                        )
                    }
                }
                
                Spacer()
            }
            .padding(.horizontal)
        }
        .navigationBarBackButtonHidden(true)
    }
}

#Preview {
    CatalogView()
        .environment(CoordinatorPath())
}
