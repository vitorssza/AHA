//
//  MimicaView.swift
//  AHA
//
//  Created by Vitor Silva Souza on 05/12/26.
//

import SwiftUI

struct MimicaView: View {
    @State private var coordinator = CoordinatorPath()
    @State private var showTutorial = true
    
    var body: some View {
        
        if showTutorial {
            CarouselTutorial(carousel: MimicaModel.tutorialSteps)
                .onTapGesture {
                    withAnimation {
                        showTutorial = false
                    }
                }
        } else {
            VStack(spacing: 24) {
                Text("JOGO DA\nMIMICA")
                    .font(.sourGummy(.largeTitle))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                
                Text("RODADA 1")
                    .font(.callout)
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .padding(.bottom, 34)
                
                MimicoPerson(word: "Andar")
                
                Text("Use gestos.\nNão vale falar!")
                    .fontWeight(.semibold)
                    .font(.headline)
                    .foregroundStyle(.black)
                    .multilineTextAlignment(.center)
                
                Spacer()
                
                CustomButton(
                    title: "Terminar",
                    backgroundColor: Color(.button),
                    foregroundColor: .white,
                    fontStyle: .title3,
                    isFullWidth: false,
                    action: { coordinator.popToRoot() }
                )
            }
            .frame(maxWidth: 320)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background {
                Image("backgroundMimica")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
            }
        }
    }
}

#Preview {
    MimicaView()
}
