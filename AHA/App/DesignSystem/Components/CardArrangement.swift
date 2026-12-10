//
//  CardArrangement.swift
//  AHA
//
//  Created by Juan Gabriel Borsacchi Marques on 02/12/26.
//

import SwiftUI

/// An arrangement of avatar cards for selecting a profile icon or showing the players already in a room.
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
        let orderedIcons: [ProfileIcon] = [.dog, .raven, .aligator, .bunny, .pigeon, .elephant]
        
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
        let capacities = [3, 2, 3]
        var rows: [[Player]] = []
        var start = 0
        for capacity in capacities where start < players.count {
            let end = min(start + capacity, players.count)
            rows.append(Array(players[start..<end]))
            start = end
        }
        while start < players.count {
            let end = min(start + 3, players.count)
            rows.append(Array(players[start..<end]))
            start = end
        }
        return rows
    }
    private var honeycombRoomView: some View {
        VStack(spacing: 20) {
            ForEach(Array(playerRows.enumerated()), id: \.offset) { rowIndex, row in
                HStack(spacing: rowIndex == 1 ? 36 : 14) {
                    ForEach(Array(row.enumerated()), id: \.element.id) { colIndex, player in
                        let yOffset: CGFloat = {
                            guard row.count == 3, colIndex == 1 else { return 0 }
                            if rowIndex == 0 { return -35 }
                            if rowIndex == 2 { return 35 }
                            return 0
                        }()
                        VStack(spacing: 8) {
                            CardIcon(
                                iconName: player.avatarSymbol,
                                backgroundColor: player.assignedColor?.color ?? .gray,
                                size: 82
                            )
                            Text(player.name)
                                .font(.subheadline)
                                .foregroundStyle(.white)
                                .lineLimit(1)
                        }
                        .offset(y: yOffset)
                    }
                }
            }
        }
        .padding(.vertical, 36)
        .padding(.horizontal, 8)
    }
}

#Preview("1. Seleção de Perfil (3x2)") {
    /// A preview that owns the selected icon so avatar selection can be exercised interactively.
    struct SelectionPreviewWrapper: View {
        @State private var selectedIcon: ProfileIcon = .dog
        
        var body: some View {
            ZStack {
                Color("colorBackground")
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
        Player(name: "Jogador 2", avatarSymbol: ProfileIcon.dog.rawValue, isHost: true, assignedColor: .playerYellow),
        Player(name: "Você", avatarSymbol: ProfileIcon.pigeon.rawValue, assignedColor: .playerTeal),
        Player(name: "Jogador 3", avatarSymbol: ProfileIcon.elephant.rawValue, assignedColor: .playerSkyBlue),
        Player(name: "Jogador 4", avatarSymbol: ProfileIcon.raven.rawValue, assignedColor: .playerPurple),
        Player(name: "Jogador 5", avatarSymbol: ProfileIcon.aligator.rawValue, assignedColor: .playerGreen),
        Player(name: "Jogador 6", avatarSymbol: ProfileIcon.bunny.rawValue, assignedColor: .playerPink),
        Player(name: "Jogador 7", avatarSymbol: ProfileIcon.dog.rawValue, assignedColor: .playerCoral),
        Player(name: "Jogador 8", avatarSymbol: ProfileIcon.raven.rawValue, assignedColor: .playerOrange)
    ]
    
    return ZStack {
        Color("colorBackground")
            .ignoresSafeArea()
        
        VStack {
            Text("\(mockPlayers.count) jogadores")
                .font(.headline)
                .foregroundStyle(.white)
            
            CardArrangement(
                isInRoom: true,
                selectedIcon: .constant(.dog),
                players: mockPlayers
            )
        }
    }
}
