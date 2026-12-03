//
//  ConfigTheme.swift
//  AHA
//
//  Created by Vitor Silva Souza on 03/12/26.
//

import SwiftUI

struct ConfigTheme: View {
    @Binding var selectedTheme: String
    private let themes = ["Geral", "Filmes", "Animais", "Comidas"]
    
    var body: some View {
        HStack {
            Text("Temas")
            
            Spacer()
            
            Picker("Temas", selection: $selectedTheme) {
                ForEach(themes, id: \.self) { theme in
                    Text(theme)
                }
            }
            .tint(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.black)
            )
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.gray)
        )
    }
}

#Preview {
    ConfigTheme(selectedTheme: .constant("Geral"))
}
