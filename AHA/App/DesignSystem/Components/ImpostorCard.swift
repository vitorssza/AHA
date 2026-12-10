//
//  ImpostorCard.swift
//  AHA
//
//  Created by Juan Gabriel Borsacchi Marques on 06/12/26.
//

import SwiftUI
/// The information revealed by a secret card, either the word itself or the impostor’s theme hint.
enum SecretCardState: Equatable {
    case word(String)
    case impostor(hint: String)
}

/// A revealable card for showing the local player’s secret word or impostor clue.
struct ImpostorCard: View {
    let state: SecretCardState
    var textColor: Color = .colorButtonPrimary
    var revealedHeader: String = "PALAVRA SECRETA:"
    @State private var isRevealed: Bool = false
    
    var body: some View {
        ZStack {
            cardFace(isFront: true)
                .opacity(isRevealed ? 0 : 1)
                .rotation3DEffect(
                    .degrees(isRevealed ? 180 : 0),
                    axis: (x: 0, y: 1, z: 0),
                    perspective: 0.5
                )
            
            cardFace(isFront: false)
                .opacity(isRevealed ? 1 : 0)
                .rotation3DEffect(
                    .degrees(isRevealed ? 0 : -180),
                    axis: (x: 0, y: 1, z: 0),
                    perspective: 0.5
                )
        }
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                isRevealed.toggle()
            }
        }
    }
    
    private func cardFace(isFront: Bool) -> some View {
        VStack {
            VStack {
                Text("CONFIDENCIAL")
                    .font(.sourGummy(.headline))
                    .foregroundStyle(.black)
                    .padding(.top, 14)
                
                Rectangle()
                    .fill(.black)
                    .frame(height: 2)
                
                Spacer()
                
                if isFront {
                    topSecretContent
                } else {
                    revealedContent
                }
                
                Spacer()
                
                Rectangle()
                    .fill(.black)
                    .frame(height: 2)
                
                Text(isFront ? "TOQUE PARA REVELAR A PALAVRA" : "TOQUE PARA ESCONDER")
                    .font(.sourGummy(.headline))
                    .foregroundStyle(.black)
                    .padding(.bottom, 14)
            }
            .padding(.horizontal)
            .frame(maxWidth: .infinity)
            .frame(height: 250)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(.black, lineWidth: 2)
            )
        }
        .padding()
        .background(.colorCards)
        .clipShape(RoundedRectangle(cornerRadius: 26))
    }
    
    private var topSecretContent: some View {
        Text("TOP\nSECRET")
            .font(.sourGummy(.title))
            .fontWeight(.bold)
            .multilineTextAlignment(.center)
            .foregroundStyle(.colorButtonPrimary)
            .padding(.horizontal, 32)
            .padding(.vertical, 12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(.colorButtonPrimary, lineWidth: 2.5)
            )
            .rotationEffect(.degrees(-6))
    }
    
    @ViewBuilder
    private var revealedContent: some View {
        switch state {
        case .word(let word):
            VStack(spacing: 8) {
                Text(revealedHeader)
                    .font(.sourGummy(.headline))
                    .foregroundStyle(.black.opacity(0.8))
                    .padding(.bottom)
                Text(word.uppercased())
                    .font(.sourGummy(.largeTitle))
                    .fontWeight(.bold)
                    .foregroundStyle(.colorButtonPrimary)
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.5)
                
                Rectangle()
                    .fill(.colorButtonPrimary)
                    .frame(width: 48, height: 2)
            }
            
        case .impostor(let hint):
            VStack(spacing: 10) {
                Text("IMPOSTOR")
                    .font(.sourGummy(.largeTitle))
                    .fontWeight(.bold)
                    .foregroundStyle(textColor)
                Rectangle()
                    .fill(textColor)
                    .frame(width: 48, height: 2)
                Text("Dica: \(hint)")
                    .font(.sourGummy(.headline))
                    .foregroundStyle(.black.opacity(0.8))
                    .padding(.top)
            }
        }
    }
}

#Preview("Palavra Sorteada:") {
    let entry = WordCatalog.randomEntry(for: .general)
    ZStack {
        Color("colorBackground").ignoresSafeArea()
        ImpostorCard(state: .word(entry.word))
            .padding(24)
    }
}

#Preview("Impostor") {
    let entry = WordCatalog.randomEntry(for: .general)
    ZStack {
        Color("colorBackground").ignoresSafeArea()
        ImpostorCard(state: .impostor(hint: entry.actualTheme.rawValue))
            .padding(24)
    }
}
