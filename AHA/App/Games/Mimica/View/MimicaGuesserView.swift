//
//  MimicaGuesserView.swift
//  AHA
//
//  Created by Vitor Silva Souza on 07/12/26.
//

import SwiftUI

struct MimicaGuesserView: View {
    let currentRound: Int
    let totalRounds: Int
    let themeHint: String
    let mimicPlayer: Player?
    let isHost: Bool
    let isLastRound: Bool
    let onNextRound: () -> Void

    var body: some View {
        VStack(spacing: 24) {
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
            .padding(.top, 20)

            Spacer()

            VStack(spacing: 16) {
                if let mimicPlayer {
                    CardIcon(
                        iconName: mimicPlayer.avatarSymbol,
                        backgroundColor: mimicPlayer.assignedColor?.color ?? .gray,
                        size: 110
                    )

                    Text("\(mimicPlayer.name) está fazendo a mímica!")
                        .font(.sourGummy(.title2))
                        .foregroundStyle(.black)
                        .multilineTextAlignment(.center)
                }

                Text("Tema: \(themeHint)")
                    .font(.sourGummy(.headline))
                    .foregroundStyle(.black.opacity(0.75))

                Text("Observe os gestos e tente\nadivinhar a palavra!")
                    .font(.sourGummy(.callout))
                    .foregroundStyle(.black.opacity(0.8))
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 24)

            Spacer()

            if isHost {
                CustomButton(
                    title: isLastRound ? "Próximo jogo" : "Próxima rodada",
                    backgroundColor: Color(.button),
                    foregroundColor: .white,
                    fontStyle: .title3,
                    isFullWidth: true,
                    action: onNextRound
                )
                .padding(.horizontal, 40)
                .padding(.bottom, 24)
            } else {
                Text("Aguarde a rodada terminar...")
                    .font(.sourGummy(.callout))
                    .foregroundStyle(.black.opacity(0.75))
                    .padding(.bottom, 24)
            }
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
            assignedColor: .yellow
        ),
        isHost: false,
        isLastRound: false,
        onNextRound: {}
    )
}
