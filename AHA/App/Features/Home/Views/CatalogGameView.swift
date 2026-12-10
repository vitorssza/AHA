//
//  CatalogGameView.swift
//  AHA
//
//  Created by Pedro Henrique Hossaka Teruel on 04/12/26.
//

import SwiftUI

/// The detail page for one catalog game, including its introduction, instructions, and tip.
struct CatalogGameView: View {
    
    @Environment(CoordinatorPath.self) private var coordinator
    
    let game: GameInfo
    
    var body: some View {
        
        ZStack {
            Color("colorBackground")
                .noise(opacity: 0.1)
                .ignoresSafeArea()
            
            ScrollView {
                
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 20){
                        GameCard(
                            action: {},
                            gameType: game.gameType,
                            gameName: game.gameName,
                            gameDescription: game.gameDescription,
                            gameCardImg: game.gameCardImg,
                            backgroundColor: game.backgroundColor
                        )
                        
                        Text(game.introductionTitle)
                            .font(.sourGummy(.title3))
                            .foregroundStyle(.white)
                        
                        Text(game.introductionDescription)
                            .font(.callout)
                            .foregroundStyle(.secondary)
                    }
                    
                    
                    Text("PASSO A PASSO")
                        .font(.caption)
                        .tracking(2)
                        .foregroundStyle(.white)
                    
                    VStack(spacing: 18){
                        ForEach(game.steps.indices, id: \.self) { index in
                            
                            GameStepRow(
                                number: index + 1,
                                title: game.steps[index].title,
                                description: game.steps[index].description,
                                icon: game.steps[index].icon,
                                backgroundColor: game.backgroundColor
                            )
                        }
                        GameTipCard(
                            tip: game.tip,
                            color: Color(game.backgroundColor)
                        )
                    }
                }
                .padding()
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Como jogar")
                    .font(.sourGummy(.title2))
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
            }
            
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    coordinator.pop()
                } label: {
                    Image(systemName: "chevron.left")
                        .foregroundStyle(.white)
                    
                }
                .buttonStyle(.plain)
            }
        }
    }
}

#Preview {
    NavigationStack {
        CatalogGameView(game: GameData.impostor)
    }
    .environment(CoordinatorPath())
}
