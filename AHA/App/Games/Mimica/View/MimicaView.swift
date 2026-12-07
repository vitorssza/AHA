//
//  MimicaView.swift
//  AHA
//
//  Created by Vitor Silva Souza on 05/12/26.
//

import SwiftUI

struct MimicaView: View {
    @State var viewModel: MimicaViewModel
    @State private var showTutorial = true

    var body: some View {
        Group {
            if showTutorial {
                CarouselTutorial(carousel: MimicaModel.tutorialSteps) {
                    withAnimation {
                        showTutorial = false
                    }
                }
            } else if viewModel.state == nil {
                ZStack {
                    Color("BackgroundColor")
                        .noise(opacity: 0.1)
                        .ignoresSafeArea()
                    ProgressView()
                        .tint(.white)
                }
            } else if viewModel.isLocalPlayerMimic {
                mimicActorView
            } else {
                MimicaGuesserView(
                    currentRound: viewModel.currentRound,
                    totalRounds: viewModel.totalRounds,
                    themeHint: viewModel.themeHint,
                    mimicPlayer: viewModel.mimicPlayer,
                    isHost: viewModel.isHost,
                    isLastRound: viewModel.isLastRound,
                    onNextRound: {
                        viewModel.nextRoundOrFinish()
                    }
                )
            }
        }
        .onAppear {
            if viewModel.state == nil {
                viewModel.startGame()
            }
        }
    }

    private var mimicActorView: some View {
        VStack(spacing: 24) {
            VStack(spacing: 6) {
                Text("JOGO DA\nMÍMICA")
                    .font(.sourGummy(.largeTitle))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)

                Text("RODADA \(viewModel.currentRound) DE \(viewModel.totalRounds)")
                    .font(.callout)
                    .foregroundStyle(.white.opacity(0.85))
            }
            .padding(.top, 20)
            .padding(.bottom, 16)

            MimicoPerson(word: viewModel.currentWord)

            Text("Use gestos.\nNão vale falar!")
                .fontWeight(.semibold)
                .font(.headline)
                .foregroundStyle(.black)
                .multilineTextAlignment(.center)

            Spacer()

            CustomButton(
                title: viewModel.isLastRound ? "Finalizar" : "Próxima rodada",
                backgroundColor: Color(.button),
                foregroundColor: .white,
                fontStyle: .title3,
                isFullWidth: false
            ) {
                viewModel.finishCurrentRound()
            }
            .padding(.bottom, 24)
        }
        .frame(maxWidth: 320)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            Image("backgroundMimica")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
        }
    }
}

#Preview("Mímico") {
    let p1 = Player(name: "Juan", avatarSymbol: ProfileIcon.bunny.rawValue, isHost: true, assignedColor: .pink)
    let p2 = Player(name: "Pedro", avatarSymbol: ProfileIcon.dog.rawValue, assignedColor: .yellow)

    let vm = MimicaViewModel(
        players: [p1, p2],
        localPlayerID: p1.id,
        isHost: true,
        totalRounds: 3,
        theme: .general
    )
    MimicaView(viewModel: vm)
}
