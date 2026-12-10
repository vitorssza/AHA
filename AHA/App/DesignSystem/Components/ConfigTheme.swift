//
//  ConfigTheme.swift
//  AHA
//
//  Created by Vitor Silva Souza on 03/12/26.
//

import SwiftUI

/// A schedule editor control for choosing the word category used by a game.
struct ConfigTheme: View {
    @Binding var selectedTheme: String
    private let themes: [String] = (
        [WordTheme.general] + WordTheme.allCases.filter { $0 != .general }
    ).map(\.rawValue)
    
    var body: some View {
        HStack(spacing: 60) {
            Text("Temas")
                .font(.sourGummy(.title3))
                .foregroundStyle(.white)
                .frame(width: 90, alignment: .leading)
            
            Menu {
                ForEach(themes, id: \.self) { theme in
                    Button {
                        selectedTheme = theme
                    } label: {
                        HStack {
                            Text(theme)
                            if selectedTheme == theme {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            } label: {
                HStack {
                    Text(selectedTheme)
                        .font(.sourGummy(.title3))
                    
                    Spacer()
                    
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.caption.bold())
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
    ConfigTheme(selectedTheme: .constant(WordTheme.general.rawValue))
}
