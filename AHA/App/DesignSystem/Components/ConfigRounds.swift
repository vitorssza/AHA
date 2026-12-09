//
//  ConfigRounds.swift
//  AHA
//
//  Created by Vitor Silva Souza on 03/12/26.
//

import SwiftUI

/// A schedule editor control that adjusts the selected number of rounds.
struct ConfigRounds: View {
    @Binding var rounds: Int
    
    var body: some View {
        HStack(spacing: 60) {
            Text("Rodadas")
                .font(.sourGummy(.title3))
                .foregroundStyle(.white)
                .frame(width: 90, alignment: .leading)
            
            HStack {
                Button {
                    if rounds > 1 {
                        rounds -= 1
                    }
                } label: {
                    Image(systemName: "minus")
                        .frame(width: 24, height: 24)
                        .contentShape(Rectangle())
                }
                .disabled(rounds <= 1)
                .opacity(rounds <= 1 ? 0.3 : 1.0)
                
                Spacer()
                
                Text("\(rounds)")
                    .monospacedDigit()
                    .font(.sourGummy(.title3))
                
                Spacer()
                
                Button {
                    if rounds < 10 {
                        rounds += 1
                    }
                } label: {
                    Image(systemName: "plus")
                        .frame(width: 24, height: 24)
                        .contentShape(Rectangle())
                }
                .disabled(rounds >= 10)
                .opacity(rounds >= 10 ? 0.3 : 1.0)
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(.systemGray4))
            )
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemGray5))
        )
    }
}

#Preview {
    ConfigRounds(rounds: .constant(1))
        .preferredColorScheme(.dark)
}
