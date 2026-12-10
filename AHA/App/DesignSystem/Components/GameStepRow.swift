//
//  GameStepRow.swift
//  AHA
//
//  Created by Pedro Henrique Hossaka Teruel on 07/12/26.
//

import SwiftUI

/// An illustrated instruction in a catalog game’s list of steps.
struct GameStepRow: View {
    
    let number: Int
    let title: String
    let description: String
    let icon: String
    let backgroundColor: Color
    
    var body: some View {
        
        HStack(alignment: .top, spacing: 14) {
            
            Image(systemName: icon)
                .font(.system(size: 30, weight: .medium))
                .foregroundStyle(.white)
                .frame(width: 72, height: 72)
                .background(backgroundColor)
                .clipShape(RoundedRectangle(cornerRadius: 14))
            
            VStack(alignment: .leading, spacing: 8) {
                
                Text("\(number) - \(title)")
                    .font(.headline)
                    .foregroundStyle(.white)
                
                Text(description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer(minLength: 0)
        }
    }
}

#Preview {
    GameStepRow(
        number: 1,
        title: "Veja a sua palavra",
        description: "Todos recebem a mesma palavra.",
        icon: "envelope",
        backgroundColor: .pink
    )
    .padding()
    .preferredColorScheme(.dark)
}
