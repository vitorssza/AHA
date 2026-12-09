//
//  CarouselGames.swift
//  AHA
//
//  Created by Vitor Silva Souza on 03/12/26.
//

import SwiftUI

/// A game picker that moves through the available game identifiers and updates the selected
/// game.
struct CarouselGames: View {
    @Binding var selectedGame: GameID
    @State private var isAnimating: Bool = false
    
    private let games = GameID.allCases
    
    private var currentIndex: Int {
        games.firstIndex(of: selectedGame) ?? 0
    }
    
    var body: some View {
        TabView(selection: $selectedGame) {
            ForEach(games, id: \.self) { game in
                Color.clear
                    .overlay {
                        Image("\(game.rawValue)Carousel")
                            .resizable()
                            .scaledToFit()
                              }
                    .clipped()
                    .tag(game)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .frame(height: 200)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            HStack {
                arrowButton(arrow: "LeftCarousel", isVisible: currentIndex > 0) {
                    move(by: -1)
                }
                
                Spacer()
                
                arrowButton(arrow: "RightCarousel", isVisible: currentIndex < games.count - 1) {
                    move(by: 1)
                }
            }
            .padding(.horizontal, 12)
        }
    }

    private func move(by offset: Int) {
        let targetIndex = currentIndex + offset
        guard !isAnimating, games.indices.contains(targetIndex) else { return }
        isAnimating = true
        selectedGame = games[targetIndex]
        Task {
            try? await Task.sleep(for: .milliseconds(300))
            isAnimating = false
        }
    }
    
    private func arrowButton(
        arrow: String,
        isVisible: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(arrow)
                .resizable()
                .scaledToFit()
                .frame(width: 34, height: 34)
        }
        .opacity(isVisible ? 1 : 0)
        .disabled(!isVisible)
        .animation(.easeInOut(duration: 0.2), value: isVisible)
    }
}

#Preview {
    CarouselGames(selectedGame: .constant(.impostor))
}
