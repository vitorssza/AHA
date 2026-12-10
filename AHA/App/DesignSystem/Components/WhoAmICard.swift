//
//  WhoAmICard.swift
//  AHA
//
//  Created by Juan Gabriel Borsacchi Marques on 07/12/26.
//

import SwiftUI

/// The identity, appearance, word visibility, and highlight state of one player’s Who Am I card.
struct WhoAmICardItem: Identifiable, Equatable {
    let id: UUID
    let displayName: String
    let avatarSymbol: String
    let backgroundColor: Color
    let word: String
    var isWordHidden: Bool = false
    var isHighlighted: Bool = false
}

/// A paged collection of the players’ identity cards for a Who Am I round.
struct WhoAmICard: View {
    let items: [WhoAmICardItem]
    
    @State private var currentPage: Int = 0
    @State private var dragOffset: CGFloat = 0
    @State private var isRevealed: Bool = false
    
    private var pages: [[WhoAmICardItem]] {
        stride(from: 0, to: items.count, by: 3).map {
            Array(items[$0..<min($0 + 3, items.count)])
        }
    }
    
    var body: some View {
        ZStack {
            coverCard
                .opacity(isRevealed ? 0 : 1)
                .rotation3DEffect(
                    .degrees(isRevealed ? 180 : 0),
                    axis: (x: 0, y: 1, z: 0),
                    perspective: 0.5
                )
                .allowsHitTesting(!isRevealed)
            
            pagesDeck
                .opacity(isRevealed ? 1 : 0)
                .rotation3DEffect(
                    .degrees(isRevealed ? 0 : -180),
                    axis: (x: 0, y: 1, z: 0),
                    perspective: 0.5
                )
                .allowsHitTesting(isRevealed)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                isRevealed.toggle()
            }
        }
        .padding(.horizontal, 28)
        .padding(.bottom, 16)
        .frame(height: 400)
    }
    
    private var coverCard: some View {
        VStack {
            VStack {
                Text("CONFIDENCIAL")
                    .font(.sourGummy(.headline))
                    .foregroundStyle(.black)
                    .padding(.top)
                
                Rectangle()
                    .fill(.black)
                    .frame(height: 2)
                
                Spacer()
                
                Text("TOP\nSECRET")
                    .font(.sourGummy(.title))
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.button)
                    .padding(.horizontal, 32)
                    .padding(.vertical, 12)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(.button, lineWidth: 2.5)
                    )
                    .rotationEffect(.degrees(-6))
                
                Spacer()
                
                Rectangle()
                    .fill(.black)
                    .frame(height: 2)
                
                Text("TOQUE PARA REVELAR PALAVRAS")
                    .font(.sourGummy(.headline))
                    .foregroundStyle(.black)
                    .padding(.bottom, 10)
            }
            .padding(.horizontal, 18)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(.black, lineWidth: 2)
            )
        }
        .padding(10)
        .background(.backgroundListItem)
        .clipShape(RoundedRectangle(cornerRadius: 26))
        .shadow(color: .black.opacity(0.28), radius: 8, x: 0, y: 4)
    }
    
    private var pagesDeck: some View {
        ZStack {
            ForEach(pages.indices, id: \.self) { index in
                let isFront = (index == currentPage)
                let progress = min(abs(dragOffset) / 140, 1)
                
                WhoAmIPageCard(
                    items: pages[index],
                    pageIndicator: "\(index + 1)/\(pages.count)",
                    hasMorePages: pages.count > 1
                )
                .shadow(color: .black.opacity(isFront ? 0.28 : 0.15), radius: 8, x: 0, y: 4)
                .scaleEffect(isFront ? 1.0 : 0.96 + (0.04 * progress))
                .offset(
                    x: isFront ? dragOffset : 14 * (1 - progress),
                    y: isFront ? 0 : 16 * (1 - progress)
                )
                .rotationEffect(
                    isFront
                    ? .degrees(Double(dragOffset) / 25)
                    : .degrees(2 * (1 - progress))
                )
                .zIndex(isFront ? 1 : 0)
                .allowsHitTesting(isFront)
                .gesture(
                    DragGesture(minimumDistance: 20)
                        .onChanged { value in
                            guard pages.count > 1, isFront else { return }
                            dragOffset = value.translation.width
                        }
                        .onEnded { value in
                            guard pages.count > 1, isFront else { return }
                            
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                                if abs(value.translation.width) > 90 {
                                    currentPage = (currentPage + 1) % pages.count
                                }
                                dragOffset = 0
                            }
                        }
                )
            }
        }
    }
}

/// The individual player card that displays an identity or hides the word according to its
/// presentation state.
private struct WhoAmIPageCard: View {
    let items: [WhoAmICardItem]
    let pageIndicator: String
    let hasMorePages: Bool
    
    var body: some View {
        VStack {
            VStack(spacing: 0) {
                Text("CONFIDENCIAL")
                    .font(.sourGummy(.headline))
                    .foregroundStyle(.black)
                    .padding(.top, 14)
                    .padding(.bottom, 10)
                
                Rectangle()
                    .fill(.black)
                    .frame(height: 2)
                
                VStack(alignment: .leading, spacing: 18) {
                    ForEach(items) { item in
                        HStack(spacing: 14) {
                            CardIcon(
                                iconName: item.avatarSymbol,
                                backgroundColor: item.backgroundColor,
                                size: 54
                            )
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.displayName)
                                    .font(.sourGummy(.headline))
                                    .foregroundStyle(item.isHighlighted ? .button : .black)
                                
                                if item.isWordHidden {
                                    Rectangle()
                                        .fill(.black)
                                        .frame(width: 120, height: 18)
                                } else {
                                    Text(item.word)
                                        .font(.sourGummy(.subheadline))
                                        .foregroundStyle(item.isHighlighted ? .button : .black)
                                }
                            }
                            
                            Spacer()
                        }
                    }
                }
                .padding(.vertical, 20)
                
                Spacer(minLength: 0)
                
                Rectangle()
                    .fill(.black)
                    .frame(height: 2)
                
                if hasMorePages {
                    VStack(spacing: 2) {
                        HStack(spacing: 6) {
                            Image(systemName: "arrow.left")
                            Text("DESLIZE PARA O LADO (\(pageIndicator))")
                            Image(systemName: "arrow.right")
                        }
                        .font(.sourGummy(.headline))
                        .foregroundStyle(.black.opacity(0.75))
                        
                        Text("TOQUE PARA ESCONDER")
                            .font(.sourGummy(.caption))
                            .foregroundStyle(.black.opacity(0.6))
                    }
                    .padding(.vertical, 10)
                } else {
                    Text("TOQUE PARA ESCONDER")
                        .font(.sourGummy(.headline))
                        .foregroundStyle(.black)
                        .padding(.vertical, 12)
                }
            }
            .padding(.horizontal, 18)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(.black, lineWidth: 2)
            )
        }
        .padding(10)
        .background(.backgroundListItem)
        .clipShape(RoundedRectangle(cornerRadius: 26))
    }
}

#Preview("Quem Sou Eu - 6 Jogadores") {
    let mockItems: [WhoAmICardItem] = [
        WhoAmICardItem(id: UUID(), displayName: "Joice", avatarSymbol: "BunnyIcon", backgroundColor: .pink, word: "Ursinho Pooh", isHighlighted: true),
        WhoAmICardItem(id: UUID(), displayName: "Juan", avatarSymbol: "DogIcon", backgroundColor: .yellow, word: "Cebolinha"),
        WhoAmICardItem(id: UUID(), displayName: "Vitor", avatarSymbol: "RavenIcon", backgroundColor: .purple, word: "Pato Donald"),
        WhoAmICardItem(id: UUID(), displayName: "Você", avatarSymbol: "AligatorIcon", backgroundColor: .green, word: "", isWordHidden: true),
        WhoAmICardItem(id: UUID(), displayName: "Ana", avatarSymbol: "PigeonIcon", backgroundColor: .teal, word: "Shrek"),
        WhoAmICardItem(id: UUID(), displayName: "Lucas", avatarSymbol: "ElephantIcon", backgroundColor: .skyBlue, word: "Mario"),
        WhoAmICardItem(id: UUID(), displayName: "Lucas", avatarSymbol: "ElephantIcon", backgroundColor: .skyBlue, word: "Zelda"),
        WhoAmICardItem(id: UUID(), displayName: "Lucas", avatarSymbol: "ElephantIcon", backgroundColor: .skyBlue, word: "Luigi")
    ]
    
    ZStack {
        Color("BackgroundColor").ignoresSafeArea()
        WhoAmICard(items: mockItems)
    }
}
