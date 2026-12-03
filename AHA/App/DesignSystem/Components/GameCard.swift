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
                VStack(alignment: .leading, spacing: 28){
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
                .padding(.leading, 18)
                .foregroundStyle(.white)
                Image(gameCardImg)
                    .resizable()
                    .scaledToFit()
            }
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
             gameCardImg: "ImpostorCard")
}
