//
//  MimicaGuesserView.swift
//  AHA
//
//  Created by Vitor Silva Souza on 07/12/26.
//

import SwiftUI

/// The audience’s charades screen, showing the performer and theme while players guess the word.
struct MimicaGuesserView: View {
    let currentRound: Int
    let totalRounds: Int
    let themeHint: String
    let mimicPlayer: Player?
    let isHost: Bool
    let isLastRound: Bool
    let onNextRound: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            VStack(spacing: 6) {
                VStack(spacing: -16) {
                    Text("JOGO DA")
                    Text("MÍMICA")
                }
                .font(.custom("Sour Gummy", size: 40, relativeTo: .largeTitle))
                .fontWeight(.semibold)
                .foregroundStyle(.white)
                
                Text("RODADA \(currentRound) DE \(totalRounds)")
                    .font(.callout)
                    .foregroundStyle(.white.opacity(0.85))
            }
            .padding(.top, 52)
            
            Spacer()
            
            VStack(spacing: 16) {
                VStack (spacing: 24) {
                    if let mimicPlayer {
                        Text("\(mimicPlayer.name) está fazendo a mímica!")
                            .font(.sourGummy(.title))
                            .foregroundStyle(.white)
                            .multilineTextAlignment(.center)
                        
                        CardIcon(
                            iconName: mimicPlayer.avatarSymbol,
                            backgroundColor: mimicPlayer.assignedColor?.color ?? .gray,
                            size: 150
                        )
                    }
                }
                .padding(.bottom, 40)
                
                Text("Tema: \(themeHint)")
                    .font(.sourGummy(.title2))
                    .fontWeight(.semibold)
                    .foregroundStyle(.black)
                
                Text("Observe os gestos e tente\nadivinhar a palavra!")
                    .font(.sourGummy(.title3))
                    .fontWeight(.medium)
                    .foregroundStyle(.black)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 24)
            
            Spacer()
            
            Text("Aguarde quem faz a mimica terminar...")
                .font(.sourGummy(.callout))
                .foregroundStyle(.black.opacity(0.75))
                .padding(.bottom, 24)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .gameBackground()
    }
}

#Preview {
    MimicaGuesserView(
        currentRound: 1,
        totalRounds: 3,
        themeHint: "Animais",
        mimicPlayer: Player(
            name: "Pedro",
            avatarSymbol: ProfileIcon.dog.rawValue,
            assignedColor: .playerYellow
        ),
        isHost: false,
        isLastRound: false,
        onNextRound: {}
    )
}
