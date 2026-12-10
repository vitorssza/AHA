//
//  PlayAgainView.swift
//  AHA
//
//  Created by Vitor Silva Souza on 06/12/26.
//

import SwiftUI

/// The end-of-session screen where the host can return to the lobby and any player can leave.
struct PlayAgainView: View {
    var isHost: Bool = true
    var onPlayAgain: () -> Void = {}
    var onExitSession: () -> Void = {}
    
    @State private var showExitConfirmation: Bool = false
    
    var body: some View {
        VStack(spacing: 48) {
            Spacer()
            Text("Essa sessão\nfoi finalizada")
                .font(.sourGummy(.largeTitle))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
            
            VStack(spacing: 12) {
                if isHost {
                    CustomButton(
                        title: "Jogar novamente",
                        backgroundColor: Color("colorButtonPrimary"),
                        foregroundColor: .white,
                        fontStyle: .title3,
                        isFullWidth: true,
                        action: onPlayAgain
                    )
                    .padding(.horizontal, 85)
                    
                } else {
                    Text("Aguardando o Host...")
                        .font(.sourGummy(.callout))
                        .foregroundStyle(.white.opacity(0.8))
                        .padding(.bottom, 8)
                }
                
                CustomButton(
                    title: "Sair da sessão",
                    backgroundColor: .white,
                    foregroundColor: .black,
                    fontStyle: .title3,
                    isFullWidth: true,
                    action: { showExitConfirmation = true }
                )
                .padding(.horizontal, 85)
            }
            .padding(.bottom, 32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            Image("backgroundTryAgain")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
        }
        .alert("Tem certeza que deseja sair?", isPresented: $showExitConfirmation) {
            Button("Cancelar", role: .cancel) {}
            Button("Sair", role: .destructive) {
                onExitSession()
            }
        }
    }
}

#Preview {
    PlayAgainView()
}
