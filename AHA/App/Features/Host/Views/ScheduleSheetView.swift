//
//  ScheduleSheetView.swift
//  AHA
//
//  Created by Vitor Silva Souza on 03/12/26.
//

import SwiftUI

/// The editor for choosing a slot’s game, round count, and theme or removing an existing entry.
struct ScheduleSheetView: View {
    @Environment(\.dismiss) private var dismiss
    
    private let existingGame: UUID?
    
    @State private var selectedGame: GameID
    @State private var rounds: Int
    @State private var selectedTheme: String
    
    var onAdd: (GameSchedule) -> Void
    var onDelete: (() -> Void)? = nil
    
    init(
        existingSchedule: GameSchedule? = nil,
        onAdd: @escaping (GameSchedule) -> Void,
        onDelete: (() -> Void)? = nil
    ) {
        self.existingGame = existingSchedule?.id
        self._selectedGame = State(initialValue: existingSchedule?.idGame ?? .impostor)
        self._rounds = State(initialValue: existingSchedule?.rounds ?? 1)
        self._selectedTheme = State(initialValue: existingSchedule?.theme ?? WordTheme.general.rawValue)
        self.onAdd = onAdd
        self.onDelete = onDelete
    }
    
    var body: some View {
        VStack {
            VStack(alignment: .leading, spacing: 32) {
                CarouselGames(selectedGame: $selectedGame)
                    .padding(.top)
                
                VStack(alignment: .leading, spacing: 16) {
                    Text("Configure o jogo")
                        .font(.sourGummy(.title2))
                        .foregroundStyle(.white)
                    
                    ConfigRounds(rounds: $rounds)
                    ConfigTheme(selectedTheme: $selectedTheme)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 24)
            
            Spacer()
            
            VStack(spacing: 12) {
                CustomButton(
                    title: existingGame == nil ? "Adicionar Jogo" : "Salvar Alterações",
                    backgroundColor: Color(.colorButtonPrimary),
                    foregroundColor: .white,
                    fontStyle: .title3,
                    isFullWidth: true
                ) {
                    let scheduleItem = GameSchedule(
                        id: existingGame ?? UUID(),
                        idGame: selectedGame,
                        rounds: rounds,
                        theme: selectedTheme
                    )
                    onAdd(scheduleItem)
                    dismiss()
                }
                .padding(.horizontal, 85)
                
                if existingGame != nil, let onDelete {
                    Button(role: .destructive) {
                        onDelete()
                        dismiss()
                    } label: {
                        Label("Remover Jogo", systemImage: "trash")
                            .font(.sourGummy(.callout))
                            .foregroundStyle(.colorButtonPrimary)
                            .padding(.horizontal, 36)
                            .padding(.vertical, 12)
                            .background(Color(.systemGray5))
                            .clipShape(Capsule())
                    }
                    .padding(.top, 4)
                }
                
            }
            .padding(.horizontal)
            .padding(.bottom)
        }
    }
}

#Preview {
    ScheduleSheetView { _ in }
}
