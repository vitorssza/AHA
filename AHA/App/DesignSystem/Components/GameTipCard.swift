//
//  GameTipCard.swift
//  AHA
//
//  Created by Pedro Henrique Hossaka Teruel on 07/12/26.
//

import SwiftUI

/// A highlighted tip on a game’s catalog detail page.
struct GameTipCard: View {
    
    let tip: String
    let color: Color
    
    var body: some View {
        
        VStack(alignment: .leading, spacing: 8) {
            
            Text("DICA")
                .font(.sourGummy(.headline))
                .fontWeight(.bold)
                .foregroundStyle(color)
            
            Text(tip)
                .font(.subheadline)
                .foregroundStyle(.white)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(Color(white: 0.13))
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }
}

#Preview {
    GameTipCard(
        tip: "Não dê pistas tão óbvias sobre a palavra secreta.",
        color: .pink
    )
    .padding()
}
