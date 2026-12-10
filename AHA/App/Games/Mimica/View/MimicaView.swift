//
//  MimicaView.swift
//  AHA
//
//  Created by Vitor Silva Souza on 05/12/26.
//

import SwiftUI

/// The charades screen that presents the tutorial and the local role, and lets the performer finish the round.
struct MimicaView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State var viewModel: MimicaViewModel
    var onTutorialVisibilityChanged: ((Bool) -> Void)? = nil
    @State private var showTutorial: Bool
    @State private var showAdvanceConfirmation = false
    
    init(
        viewModel: MimicaViewModel,
        showTutorial: Bool = true,
        onTutorialVisibilityChanged: ((Bool) -> Void)? = nil
    ) {
        self._viewModel = State(initialValue: viewModel)
        self._showTutorial = State(initialValue: showTutorial)
        self.onTutorialVisibilityChanged = onTutorialVisibilityChanged
    }
    
    var body: some View {
        Group {
            if showTutorial {
                CarouselTutorial(carousel: MimicaModel.tutorialSteps) {
                    withAnimation {
                        showTutorial = false
                    }
                }
            } else if viewModel.state == nil {
                ProgressView()
                    .tint(.white)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .gameBackground()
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
    
    private var mimicActorView: some View {
        VStack(spacing: 20) {
            VStack(spacing: 6) {
                VStack(spacing: -16) {
                    Text("JOGO DA")
                    Text("MÍMICA")
                }
                .font(.custom("Sour Gummy", size: 40, relativeTo: .largeTitle))
                .fontWeight(.semibold)
                .foregroundStyle(.white)
                .padding(.top, 48)
                
                Text("RODADA \(viewModel.currentRound) DE \(viewModel.totalRounds)")
                    .font(.callout)
                    .foregroundStyle(.white.opacity(0.85))
            }
            .padding(.top, 20)
            
            Spacer()
            
            ImpostorCard(
                state: .word(viewModel.currentWord),
                revealedHeader: "SUA PALAVRA É:"
            )
            .padding(.horizontal, 24)
            
            Text("Use gestos.\nNão vale falar!")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundStyle(.black)
                .multilineTextAlignment(.center)
                .padding(.top, 8)
            
            Spacer()
            
            CustomButton(
                title: viewModel.isLastRound ? "Finalizar" : "Próxima rodada",
                backgroundColor: Color(.colorButtonPrimary),
                foregroundColor: .white,
                fontStyle: .title3,
                isFullWidth: true
            ) {
                showAdvanceConfirmation = true
            }
            .padding(.horizontal, 85)
            .padding(.bottom, 24)
            .alert(
                viewModel.isLastRound
                ? "Confirma que alguém acertou e deseja finalizar?"
                : "Confirma que alguém acertou e deseja ir para a próxima rodada?",
                isPresented: $showAdvanceConfirmation
            ) {
                Button("Cancelar", role: .cancel) {}
                Button("Confirmar") {
                    viewModel.finishCurrentRound()
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .gameBackground()
    }
}

#Preview("Mímico") {
    let p1 = Player(name: "Juan", avatarSymbol: ProfileIcon.bunny.rawValue, isHost: true, assignedColor: .playerPink)
    let p2 = Player(name: "Pedro", avatarSymbol: ProfileIcon.dog.rawValue, assignedColor: .playerYellow)
    
    let vm = MimicaViewModel(
        players: [p1, p2],
        localPlayerID: p1.id,
        isHost: true,
        totalRounds: 3,
        theme: .general
    )
    let forcedState = MimicaGameState(
        round: 1,
        totalRounds: 3,
        themeHint: "Ações",
        secretWord: "Andar de Bicicleta",
        mimicPlayerID: p1.id
    )
    if let data = try? JSONEncoder().encode(MimicaNetworkAction.syncState(forcedState)) {
        vm.handleReceivedEvent(data)
    }
    
    return MimicaView(viewModel: vm, showTutorial: false)
}
