//
//  ImpostorView.swift
//  AHA
//
//  Created by Vitor Silva Souza on 05/12/26.
//

import SwiftUI

/// The local player’s Impostor screen for learning the rules, viewing their clue, and moving from discussion to voting.
struct ImpostorView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State var viewModel: ImpostorViewModel
    var onExitSession: () -> Void = {}
    var onTutorialVisibilityChanged: ((Bool) -> Void)? = nil
    
    private var readyCount: Int {
        viewModel.state?.readyToVoteIDs.count ?? 0
    }
    
    private var hasRequestedVote: Bool {
        viewModel.state?.readyToVoteIDs.contains(viewModel.localPlayerID) ?? false
    }
    
    private var allVotesSubmitted: Bool {
        guard let state = viewModel.state else { return false }
        return state.votes.count >= viewModel.players.count
    }
    
    @State private var showTutorial = true
    
    var body: some View {
        Group {
            if showTutorial {
                CarouselTutorial(carousel: ImpostorModel.tutorialSteps) {
                    withAnimation {
                        showTutorial = false
                    }
                }
            } else {
                
                
                VStack(spacing: 20) {
                    VStack(spacing: 6) {
                        VStack(spacing: -16) {
                            Text("JOGO DO")
                            Text("IMPOSTOR")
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
                    
                    ImpostorCard(state: viewModel.cardState)
                        .padding(.horizontal, 24)
                    
                    VStack(spacing: 6) {
                        Text("Faça perguntas para\ndescobrir o impostor")
                            .font(.title3)
                            .fontWeight(.semibold)
                            .foregroundStyle(.black)
                            .multilineTextAlignment(.center)
                            .padding(.top, 8)
                        
                        
                    }
                    .padding(.top, 8)
                    
                    Spacer()
                    
                    VStack(spacing: 10) {
                        Text("Jogadores prontos para votar: \(readyCount)/\(viewModel.players.count)")
                            .font(.subheadline)
                            .foregroundStyle(.black)
                        
                        CustomButton(
                            title: hasRequestedVote ? "AGUARDANDO..." : "IR PARA VOTAÇÃO",
                            backgroundColor: hasRequestedVote ? Color(white: 0.35) : Color(.colorButtonPrimary),
                            foregroundColor: .white,
                            fontStyle: .title3,
                            isFullWidth: true
                        ) {
                            viewModel.requestVote()
                        }
                        .disabled(hasRequestedVote)
                        .padding(.horizontal, 85)
                    }
                    .padding(.bottom, 24)
                }
                
                .gameBackground()
                .fullScreenCover(isPresented: Binding(
                    get: { viewModel.state?.isVotingOpen ?? false },
                    set: { _ in }
                )) {
                    if allVotesSubmitted {
                        ImpostorResultView(viewModel: viewModel)
                    } else {
                        ImpostorVotingView(
                            players: viewModel.players,
                            localPlayerID: viewModel.localPlayerID,
                            votesCount: viewModel.state?.votes.count ?? 0,
                            onConfirmVote: { targetID in
                                viewModel.submitVote(targetID: targetID)
                            },
                            onExit: onExitSession
                        )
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

/// The round result showing whether a unique highest vote identified the impostor, with advancement controls for the host.
private struct ImpostorResultView: View {
    var viewModel: ImpostorViewModel
    
    private var voteCounts: [UUID: Int] {
        guard let votes = viewModel.state?.votes else { return [:] }
        return Dictionary(grouping: votes.values, by: { $0 }).mapValues(\.count)
    }
    
    private var isTie: Bool {
        guard let maxVotes = voteCounts.values.max() else { return false }
        return voteCounts.values.filter { $0 == maxVotes }.count > 1
    }
    
    private var mostVotedPlayer: Player? {
        guard !isTie,
              let topID = voteCounts.max(by: { $0.value < $1.value })?.key else {
            return nil
        }
        return viewModel.players.first { $0.id == topID }
    }
    
    private var wasImpostorCaught: Bool {
        guard let mostVoted = mostVotedPlayer,
              let impostorID = viewModel.state?.impostorPlayerID else { return false }
        return mostVoted.id == impostorID
    }
    
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            Text(wasImpostorCaught ? "IMPOSTOR\nDESCOBERTO!" : "O IMPOSTOR\nESCAPOU!")
                .font(.sourGummy(.largeTitle))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
            
            if isTie {
                Text("Empate na votação!")
                    .font(.sourGummy(.title3))
                    .foregroundStyle(.white)
            } else if let mostVoted = mostVotedPlayer {
                VStack(spacing: 12) {
                    CardIcon(
                        iconName: mostVoted.avatarSymbol,
                        backgroundColor: mostVoted.assignedColor?.color ?? .gray,
                        size: 95
                    )
                    Text("\(mostVoted.name) foi o mais votado")
                        .font(.sourGummy(.title3))
                        .foregroundStyle(.white)
                }
            }
            
            if let secretWord = viewModel.state?.secretWord {
                Text("A palavra era: \(secretWord)")
                    .font(.sourGummy(.headline))
                    .foregroundStyle(.white.opacity(0.85))
            }
            
            Spacer()
            
            if viewModel.isHost {
                CustomButton(
                    title: viewModel.isLastRound ? "Próximo jogo" : "Próxima rodada",
                    backgroundColor: Color(.colorButtonPrimary),
                    foregroundColor: .white,
                    fontStyle: .title3,
                    isFullWidth: true
                ) {
                    viewModel.nextRoundOrFinish()
                }
                .padding(.horizontal, 85)
                .padding(.bottom, 24)
            } else {
                Text("Aguarde o Host avançar...")
                    .font(.sourGummy(.callout))
                    .foregroundStyle(.white.opacity(0.75))
                    .padding(.bottom, 24)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            Color("colorBackground")
                .noise(opacity: 0.1)
                .ignoresSafeArea()
        }
    }
}

#Preview {
    let p1 = Player(name: "Juan", avatarSymbol: ProfileIcon.bunny.rawValue, isHost: true, assignedColor: .playerPink)
    let p2 = Player(name: "Pedro", avatarSymbol: ProfileIcon.dog.rawValue, assignedColor: .playerYellow)
    let p3 = Player(name: "Vitor", avatarSymbol: ProfileIcon.raven.rawValue, assignedColor: .playerPurple)
    
    let vm = ImpostorViewModel(
        players: [p1, p2, p3],
        localPlayerID: p1.id,
        isHost: true,
        totalRounds: 3,
        theme: .general
    )
    ImpostorView(viewModel: vm)
}
