//
//  ScheduleSheetView.swift
//  AHA
//
//  Created by Vitor Silva Souza on 03/12/26.
//

import SwiftUI

struct ScheduleSheetView: View {
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedGame: GameID = .impostor
    @State private var rounds: Int = 1
    @State private var selectedTheme: String = "Geral"
    
    var onAdd: (GameSchedule) -> Void
    
    var body: some View {
        VStack {
            VStack(alignment: .leading, spacing: 32) {
                CarouselGames(selectedGame: $selectedGame)
                
                VStack(alignment: .leading, spacing: 16) {
                    Text("Configure o jogo")
                        .font(.headline)
                    
                    ConfigRounds(rounds: $rounds)
                    ConfigTheme(selectedTheme: $selectedTheme)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 24)
            
            Spacer()
            
            Button("Adicionar Jogo") {
                let scheduleItem = GameSchedule(
                    idGame: selectedGame,
                    rounds: rounds,
                    theme: selectedTheme
                )
                onAdd(scheduleItem)
                dismiss()
            }
            .buttonStyle(.borderedProminent)
        }
    }
}

#Preview {
    ScheduleSheetView { _ in }
}
