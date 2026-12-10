//
//  ImpostorVotingView.swift
//  AHA
//
//  Created by Juan Gabriel Borsacchi Marques on 07/12/26.
//


import SwiftUI

/// The ballot where a player chooses and confirms one suspect and sees how many votes are outstanding.
struct ImpostorVotingView: View {
    let players: [Player]
    let localPlayerID: UUID
    let votesCount: Int
    let onConfirmVote: (UUID) -> Void
    let onExit: () -> Void
    
    private var remainingVotes: Int {
        max(0, players.count - votesCount)
    }
    
    private var remainingVotesText: String {
        switch remainingVotes {
        case 0: return "Todos votaram!"
        case 1: return "Falta 1 jogador votar"
        default: return "Faltam \(remainingVotes) jogadores votarem"
        }
    }
    
    @State private var selectedPlayerID: UUID?
    @State private var hasConfirmed: Bool = false
    @State private var showExitConfirmation: Bool = false
    @State private var showVoteConfirmation: Bool = false
    @State private var showRules: Bool = false
    
    private var selectedPlayer: Player? {
        players.first { $0.id == selectedPlayerID }
    }
    
    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14)
    ]
    
    var body: some View {
        ZStack {
            Color("colorBackground")
                .noise(opacity: 0.1)
                .ignoresSafeArea()
            
            VStack(spacing: 16) {
                HStack {
                    Button {
                        showExitConfirmation = true
                    } label: {
                        Text("Sair")
                            .font(.sourGummy(.callout))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 8)
                            .background(Color(.colorButtonPrimary))
                            .clipShape(Capsule())
                    }
                    Spacer()
                    Button {
                        showRules = true
                    } label: {
                        Image(systemName: "questionmark")
                            .font(.sourGummy(.callout))
                            .fontWeight(.bold)
                            .foregroundStyle(.white)
                            .frame(width: 36, height: 36)
                            .background(Color(.colorButtonPrimary))
                            .clipShape(Circle())
                    }
                    .accessibilityLabel("Regras")
                }
                .padding(.top, 8)
                
                VStack(spacing: 8) {
                    VStack(spacing: -16) {
                        Text("QUEM É")
                        Text("O IMPOSTOR")
                    }
                    .font(.custom("Sour Gummy", size: 40, relativeTo: .largeTitle))
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)
                    
                    Text("Toque em uma pessoa para votar.\nVocê confirma antes de enviar.")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.8))
                        .multilineTextAlignment(.center)
                }
                
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 14) {
                        ForEach(players) { player in
                            let isSelected = selectedPlayerID == player.id
                            
                            Button {
                                guard !hasConfirmed else { return }
                                selectedPlayerID = player.id
                            } label: {
                                VStack(spacing: 8) {
                                    CardIcon(
                                        iconName: player.avatarSymbol,
                                        backgroundColor: player.assignedColor?.color ?? .gray,
                                        size: 82
                                    )
                                    
                                    Text(player.id == localPlayerID ? "\(player.name) (Você)" : player.name)
                                        .font(.sourGummy(.headline))
                                        .foregroundStyle(.white)
                                        .lineLimit(1)
                                    
                                    Text(player.assignedColor?.displayName ?? "")
                                        .font(.sourGummy(.caption))
                                        .foregroundStyle(.white.opacity(0.65))
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(.white.opacity(0.06))
                                .clipShape(RoundedRectangle(cornerRadius: 18))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 18)
                                        .stroke(isSelected ? Color(.colorButtonPrimary) : .white.opacity(0.12), lineWidth: isSelected ? 2.5 : 1)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 4)
                }
                
                VStack(spacing: 12) {
                    Text(remainingVotesText)
                        .font(.subheadline)
                        .foregroundStyle(.white)
                    
                    CustomButton(
                        title: hasConfirmed ? "Voto enviado!" : "Confirmar",
                        backgroundColor: selectedPlayerID != nil && !hasConfirmed ? Color(.colorButtonPrimary) : Color(white: 0.25),
                        foregroundColor: .white,
                        fontStyle: .title3,
                        isFullWidth: true
                    ) {
                        guard selectedPlayerID != nil, !hasConfirmed else { return }
                        showVoteConfirmation = true
                    }
                    .disabled(selectedPlayerID == nil || hasConfirmed)
                    .padding(.horizontal, 85)
                }
                .padding(.bottom, 16)
            }
            .padding(.horizontal, 20)
        }
        .alert("Tem certeza que deseja sair?", isPresented: $showExitConfirmation) {
            Button("Cancelar", role: .cancel) {}
            Button("Sair", role: .destructive) {
                onExit()
            }
        }
        .alert(
            "Confirmar voto em \(selectedPlayer?.name ?? "este jogador")?",
            isPresented: $showVoteConfirmation
        ) {
            Button("Cancelar", role: .cancel) {}
            Button("Confirmar") {
                guard let targetID = selectedPlayerID, !hasConfirmed else { return }
                hasConfirmed = true
                onConfirmVote(targetID)
            }
        } message: {
            Text("Você não poderá alterar seu voto depois de confirmar.")
        }
        .fullScreenCover(isPresented: $showRules) {
            CarouselTutorial(carousel: ImpostorModel.tutorialSteps) {
                showRules = false
            }
        }
    }
}
