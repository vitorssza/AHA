//
//  GameCard.swift
//  AHA
//
//  Created by Pedro Henrique Hossaka Teruel on 02/12/26.
//

import SwiftUI

struct GameCard: View {
    let action: () -> Void
    var gameType: String = "Jogo de blefe"
    var gameName: String = "Impostor"
    var gameDescription: String = "Confie nas pistas. \nDeconfie dos outros."
    var gameCardImg: String = "ImpostorCard"
    var backgroundColor: Color = .pink
    
    var body: some View {
        Button(action: action){
            HStack(){
                VStack(alignment: .leading, spacing: 2){
                    Text(gameType)
                        .font(.footnote)
                        .fontWeight(.bold)
                        .textCase(.uppercase)
                    Text(gameName)
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    Text(gameDescription)
                        .font(.callout)
                        .multilineTextAlignment(.leading)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, 18)
                .foregroundStyle(.white)
                Image(gameCardImg)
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
             gameCardImg: "ImpostorCard",
             backgroundColor: .pink)
    GameCard(action: {},
             gameType: "Jogo de advinha",
             gameName: "Quem sou eu?",
             gameDescription: "Descubra quem é você.",
             gameCardImg: "ImpostorCard",
             backgroundColor: .pink)
    GameCard(action: {},
             gameType: "Jogo de Advinha",
             gameName: "Mimica",
             gameDescription: "Descubra quem são as pessoas.",
             gameCardImg: "ImpostorCard",
             backgroundColor: .pink)
}
