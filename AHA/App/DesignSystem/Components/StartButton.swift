//
//  StartButton.swift
//  AHA
//
//  Created by Pedro Henrique Hossaka Teruel on 30/11/26.
//

import SwiftUI

struct StartButton: View {
    
    let isEnabled: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action){
            Image(systemName: "play.fill")
                .font(.largeTitle)
                .foregroundStyle(
                    isEnabled ? .black : .white
                )
                .frame(width: 100, height: 54)
                .background(
                    isEnabled ? Color.white : Color(white: 0.16)
                )
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .accessibilityLabel("Iniciar sessão")
    }
}

#Preview {
    StartButton(isEnabled: true, action: {})
        .preferredColorScheme(.dark)
}
