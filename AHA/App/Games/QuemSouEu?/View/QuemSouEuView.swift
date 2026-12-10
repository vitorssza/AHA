//
//  QuemSouEuView.swift
//  AHA
//
//  Created by Vitor Silva Souza on 05/12/26.
//

import SwiftUI

/// The Who Am I screen for consulting player cards and letting the host advance after the group finishes a round.
struct QuemSouEuView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State var viewModel: QuemSouEuViewModel
    var onTutorialVisibilityChanged: ((Bool) -> Void)? = nil
    @State private var showTutorial = true
    @State private var showAdvanceConfirmation = false
    
    var body: some View {
        Group {
            if showTutorial {
                CarouselTutorial(carousel: QuemSouModel.tutorialSteps) {
                    withAnimation {
                        showTutorial = false
                    }
                }
            } else {
                VStack(spacing: 16) {
                    VStack(spacing: 6) {
                        VStack(spacing: -16) {
                            Text("QUEM")
                            Text("SOU EU?")
                        }
                        .font(.custom("Sour Gummy", size: 40, relativeTo: .largeTitle))
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)
                        .padding(.top, 48)
                        
                        Text("RODADA \(viewModel.currentRound) DE \(viewModel.totalRounds)")
                            .font(.callout)
                            .foregroundStyle(.white.opacity(0.85))
                    }
                    .padding(.top, 16)
                    
                    Spacer()
                    
                    WhoAmICard(items: viewModel.cardItems)
                    
                    Spacer()
                    
                    if viewModel.isHost {
                        CustomButton(
                            title: viewModel.isLastRound ? "Próximo jogo" : "Próxima rodada",
                            backgroundColor: Color(.colorButtonPrimary),
                            foregroundColor: .white,
                            fontStyle: .title3,
                            isFullWidth: true
                        ) {
                            showAdvanceConfirmation = true
                        }
                        .padding(.horizontal, 85)
                        .padding(.bottom, 24)
                    } else {
                        Text("Ao final da rodada o Host irá avançar")
                            .font(.sourGummy(.callout))
                            .foregroundStyle(.black.opacity(0.75))
                            .padding(.bottom, 24)
                    }
                }
                .gameBackground()
                .alert(
                    viewModel.isLastRound ? "Ir para o próximo jogo?" : "Ir para a próxima rodada?",
                    isPresented: $showAdvanceConfirmation
                ) {
                    Button("Cancelar", role: .cancel) {}
                    Button("Confirmar") {
                        viewModel.nextRoundOrFinish()
                    }
                }
            }
        }
        .task {
            onTutorialVisibilityChanged?(showTutorial)
            if viewModel.isHost {
                if viewModel.state == nil {
                    viewModel.startGame()
                }
            } else {
                await viewModel.requestStateWhileNil()
            }
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active && !viewModel.isHost {
                viewModel.requestState()
            }
        }
        .onChange(of: showTutorial) { _, isVisible in
            onTutorialVisibilityChanged?(isVisible)
        }
    }
}

#Preview {
    let p1 = Player(
        name: "Juan",
        avatarSymbol: ProfileIcon.bunny.rawValue,
        isHost: true,
        assignedColor: .playerPink
    )
    
    let p2 = Player(
        name: "Pedro",
        avatarSymbol: ProfileIcon.dog.rawValue,
        assignedColor: .playerYellow
    )
    
    let p3 = Player(
        name: "Vitor",
        avatarSymbol: ProfileIcon.raven.rawValue,
        assignedColor: .playerPurple
    )
    
    let vm = QuemSouEuViewModel(
        players: [p1, p2, p3],
        localPlayerID: p1.id,
        isHost: true,
        totalRounds: 3,
        theme: .general
    )
    
    QuemSouEuView(viewModel: vm)
}
