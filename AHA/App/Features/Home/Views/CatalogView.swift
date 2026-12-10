//
//  CatalogView.swift
//  AHA
//
//  Created by Pedro Henrique Hossaka Teruel on 03/12/26.
//

import SwiftUI

/// The list of available game guides from which players open a game’s instructions.
struct CatalogView: View {
    
    @Environment(CoordinatorPath.self) private var coordinator
    
    var body: some View {
        
        ZStack{
            Color("BackgroundColor").noise(opacity: 0.1)
                .ignoresSafeArea()
            
            VStack(spacing: 60){
                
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
                }.padding(.top)
                
                Spacer()
            }
            .padding(.horizontal)
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Catálogo")
                    .font(.sourGummy(.title2))
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
            }
            
            ToolbarItem(placement: .topBarLeading) {
                Button(action: { coordinator.pop() }) {
                    Image(systemName: "chevron.left")
                        .foregroundStyle(.white)
                }.buttonStyle(.plain)
            }
        }
    }
}

#Preview {
    NavigationStack{
        CatalogView()
    }
    .environment(CoordinatorPath())
}
