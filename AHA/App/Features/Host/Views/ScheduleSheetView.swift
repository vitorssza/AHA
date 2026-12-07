//
//  ScheduleSheetView.swift
//  AHA
//
//  Created by Vitor Silva Souza on 03/12/26.
//

import SwiftUI

struct ScheduleSheetView: View {
    @Environment(\.dismiss) private var dismiss
    
    private let existingGame: UUID?
    
    @State private var selectedGame: GameID
    @State private var rounds: Int
    @State private var selectedTheme: String
    
    var onAdd: (GameSchedule) -> Void
    
    init(
        existingSchedule: GameSchedule? = nil,
        onAdd: @escaping (GameSchedule) -> Void
    ) {
        self.existingGame = existingSchedule?.id
        self._selectedGame = State(initialValue: existingSchedule?.idGame ?? .impostor)
        self._rounds = State(initialValue: existingSchedule?.rounds ?? 1)
        self._selectedTheme = State(initialValue: existingSchedule?.theme ?? "Geral")
        self.onAdd = onAdd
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
            
            CustomButton(
                title: existingGame == nil ? "Adicionar Jogo" : "Salvar Alterações",
                backgroundColor: Color(.button),
                foregroundColor: .white,
                fontStyle: .title3,
                isFullWidth: false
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
            .padding(.horizontal)
            .padding(.bottom)
        }
    }
}

#Preview {
    ScheduleSheetView { _ in }
}
