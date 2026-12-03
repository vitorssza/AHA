//
//  CardArrangement.swift
//  AHA
//
//  Created by Juan Gabriel Borsacchi Marques on 02/12/26.
//

import SwiftUI

struct CardArrangement: View {
    let isInRoom: Bool
    @Binding var selectedIcon: ProfileIcon
    let players: [Player]
    
    private let columns = Array(repeating: GridItem(.fixed(69), spacing: 15), count: 3)
    
    var body: some View {
        if isInRoom {
            honeycombRoomView
        } else {
            selectionGridView
        }
    }
    
    private var selectionGridView: some View {
        let orderedIcons: [ProfileIcon] = [.bunny, .raven, .aligator, .dog, .pigeon, .elephant]
        
        return LazyVGrid(columns: columns, spacing: 10) {
            ForEach(orderedIcons) { icon in
                Button {
                    selectedIcon = icon
                } label: {
                    CardIcon(
                        iconName: icon.rawValue,
                        backgroundColor: .gray,
                        isSelected: selectedIcon == icon,
                        size: 69
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding()
    }
    
    private var playerRows: [[Player]] {
        stride(from: 0, to: players.count, by: 3).map {
            Array(players[$0..<min($0 + 3, players.count)])
        }
    }
    private var honeycombRoomView: some View {
        VStack(spacing: 40) {
            ForEach(Array(playerRows.enumerated()), id: \.offset) { _, row in
                HStack(spacing: 30) {
                    ForEach(Array(row.enumerated()), id: \.element.id) { colIndex, player in
                        let shouldOffset = (row.count == 3 && colIndex == 1)
                        VStack(spacing: 10) {
                            CardIcon(
                                iconName: player.avatarSymbol,
                                backgroundColor: player.assignedColor?.color ?? .gray,
                                size: 93
                            )
                            Text(player.name)
                                .font(.subheadline)
                                .foregroundStyle(.white)
                                .lineLimit(1)
                        }
                        .offset(y: shouldOffset ? -28 : 0)
                    }
                }
            }
        }
        .padding(.top, 36)
        .padding(.horizontal)
    }
}

#Preview("1. Seleção de Perfil (3x2)") {
    struct SelectionPreviewWrapper: View {
        @State private var selectedIcon: ProfileIcon = .bunny
        
        var body: some View {
            ZStack {
                Color("BackgroundColor")
                    .ignoresSafeArea()
                
                CardArrangement(
                    isInRoom: false,
                    selectedIcon: $selectedIcon,
                    players: []
                )
            }
        }
    }
    
    return SelectionPreviewWrapper()
}

#Preview("2. Sala de Espera (Colmeia - 8 Jogadores)") {
    let mockPlayers: [Player] = [
        Player(name: "Jogador 1", avatarSymbol: ProfileIcon.dog.rawValue, isHost: true, assignedColor: .yellow),
        Player(name: "Jogador 2", avatarSymbol: ProfileIcon.pigeon.rawValue, assignedColor: .teal),
        Player(name: "Jogador 3", avatarSymbol: ProfileIcon.elephant.rawValue, assignedColor: .skyBlue),
        Player(name: "Jogador 4", avatarSymbol: ProfileIcon.raven.rawValue, assignedColor: .purple),
        Player(name: "Jogador 5", avatarSymbol: ProfileIcon.aligator.rawValue, assignedColor: .green),
        Player(name: "Jogador 6", avatarSymbol: ProfileIcon.bunny.rawValue, assignedColor: .pink),
        Player(name: "Jogador 7", avatarSymbol: ProfileIcon.dog.rawValue, assignedColor: .coral),
        Player(name: "Jogador 8", avatarSymbol: ProfileIcon.raven.rawValue, assignedColor: .orange)
    ]
    
    return ZStack {
        Color("BackgroundColor")
            .ignoresSafeArea()
        
        VStack {
            Text("\(mockPlayers.count) jogadores na sala")
                .font(.headline)
                .foregroundStyle(.white)
            
            CardArrangement(
                isInRoom: true,
                selectedIcon: .constant(.bunny),
                players: mockPlayers
            )
        }
    }
}
