//
//  PlayAgainView.swift
//  AHA
//
//  Created by Vitor Silva Souza on 06/12/26.
//

import SwiftUI

struct PlayAgainView: View {
    @State private var coordinator = CoordinatorPath()
    
    var body: some View {
        
        VStack(spacing: 48) {
            
            Spacer()
            Text("Essa sessão\nfoi finalizada")
                .font(.sourGummy(.largeTitle))
                .multilineTextAlignment(.center)
            
            VStack(spacing: 12) {
                CustomButton(
                    title: "Jogar novamente",
                    backgroundColor: Color("ButtonColor"),
                    foregroundColor: .white,
                    fontStyle: .title3,
                    isFullWidth: false,
                    action: { coordinator.push(.createRoom) }
                )
                CustomButton(
                    title: "Sair da sessão",
                    backgroundColor: .white,
                    foregroundColor: .black,
                    fontStyle: .title3,
                    isFullWidth: false,
                    action: { coordinator.popToRoot() }
                )
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            Image("backgroundTryAgain")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
        }
    }
}

#Preview {
    PlayAgainView()
}
