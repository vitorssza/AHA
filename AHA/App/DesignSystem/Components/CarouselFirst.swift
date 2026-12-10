//
//  CarouselFirst.swift
//  AHA
//
//  Created by Joice Cardoso on 07/12/26.
//

import SwiftUI

/// The opening tutorial page that introduces the selected game before its instructions.
struct CarouselFirst: View {
    var gameTitle: String = "JOGO DO IMPOSTOR"
    
    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()
            
            VStack(alignment: .leading) {
                Text(gameTitle)
                    .font(.custom("Sour Gummy", size: 16))
                    .fontWeight(.medium)
                    .foregroundStyle(.colorButtonPrimary)
                    .textCase(.uppercase)
                    .padding(.bottom, 10)
                
                VStack (alignment: .leading, spacing: -20) {
                    Text("Pare, Leia")
                    Text("e Jogue")
                }
                .font(.custom("Sour Gummy", size: 50))
                .fontWeight(.semibold)
                .foregroundStyle(.black)
                .padding(.bottom, 8)
                
                Text("Chegou a hora de conhecer\nas regras do jogo. Leia\ncom cuidado e se prepare\npara partida.")
                    .font(.body)
                    .fontWeight(.medium)
                    .foregroundStyle(.black)
                    .multilineTextAlignment(.leading)
                    .padding(.bottom, 40)
                
                Image("tutorialElephant")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 300)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.bottom)
                    .padding(.trailing,30)
                
                Spacer()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 64)
            .padding(.horizontal, 24)
        }
    }
}

#Preview {
    CarouselFirst()
}
