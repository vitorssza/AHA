//
//  GameCard.swift
//  AHA
//
//  Created by Pedro Henrique Hossaka Teruel on 02/12/26.
//

import SwiftUI

/// A selectable catalog card that introduces a game with its artwork and description.
struct GameCard: View {
    let action: () -> Void
    var gameType: String = "Jogo de blefe"
    var gameName: String = "Impostor"
    var gameDescription: String = "Confie nas pistas. \nDeconfie dos outros."
    var gameCardImg: String = "ImpostorCard"
    var backgroundColor: Color = .pink
    
    var body: some View {
        Button(action: action){
            HStack(spacing: 0){
                VStack(alignment: .leading, spacing: 2){
                    Text(gameType)
                        .font(.footnote)
                        .fontWeight(.bold)
                        .textCase(.uppercase)
                    Text(gameName)
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .lineHeight(.multiple(factor: 0.95))
                    Text(gameDescription)
                        .font(.callout)
                        .multilineTextAlignment(.leading)
                        .padding(.top)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, 18)
                .foregroundStyle(.white)
                Image(gameCardImg)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 180, height: 200, alignment: .bottomTrailing)
            }
            .frame(maxWidth: .infinity, minHeight: 170, maxHeight: 170)
            .background(Color(backgroundColor))
            .clipShape(
                RoundedRectangle(cornerRadius: 26)
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    GameCard(action: {},
             gameType: "Jogo de Blefe",
             gameName: "Impostor",
             gameDescription: "Confie nas pistas. \nDeconfie dos outros.",
             gameCardImg: "ImpostorIcon",
             backgroundColor: .pink)
    GameCard(action: {},
             gameType: "Jogo de advinha",
             gameName: "Quem sou eu?",
             gameDescription: "Descubra quem é você.",
             gameCardImg: "WhoAmIIcon",
             backgroundColor: .pink)
    GameCard(action: {},
             gameType: "Jogo de Advinha",
             gameName: "Mimica",
             gameDescription: "Descubra quem são as pessoas.",
             gameCardImg: "MimicIcon",
             backgroundColor: .pink)
}
