//
//  ConfigRounds.swift
//  AHA
//
//  Created by Vitor Silva Souza on 03/12/26.
//

import SwiftUI

struct ConfigRounds: View {
    @Binding var rounds: Int
    
    var body: some View {
        
        HStack {
            Text("Rodadas")
            
            Spacer()
            
            HStack(spacing: 24) {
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
                
                Text("\(rounds)")
                    .monospacedDigit()
                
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
            }
            .foregroundStyle(.primary)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.black))
        }
        
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.gray))
    }
}


#Preview {
    ConfigRounds(rounds: .constant(1))
}
