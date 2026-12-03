//
//  TutorialView 2.swift
//  AHA
//
//  Created by Joice Cardoso on 03/12/26.
//


//
//  RulesScreen.swift
//  AHA
//
//  Created by Joice Cardoso on 02/12/26.
//

import SwiftUI

struct TutorialView2: View {
    
    let tagjogo: String
    let imagetutorial: String
    let titletutorial: String
    let texttutorial: String

    
    var body: some View {
        ZStack {
//            Color("BackgroundColor").noise(opacity: 0.1)
//                .ignoresSafeArea
            
            Image (imagetutorial)
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            
            VStack (alignment: .leading){
                
                Text (tagjogo)
                    .font (.custom("Sour Gummy", size: 16))
                    .fontWeight(.medium)
                    .foregroundStyle(.button)
                    .textCase(.uppercase)
                
                VStack (alignment: .leading,  spacing: -15){
                    ForEach(titletutorial.components(separatedBy: "\n"), id: \.self) { linha in
                        Text(linha)
                    }
                }
                .font (.custom("Sour Gummy", size: 50))
                .fontWeight(.bold)
                .padding(.bottom, 10)
                
                Text (texttutorial)
                    .font(.system(size: 20))
                    .fontWeight(.medium)
                    .multilineTextAlignment(.leading)
                
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.bottom, 400)
            .padding(.leading, 8)
            .padding(.horizontal, 24)
            
        }
    }
}

#Preview {
    TutorialView(
        tagjogo: "Jogo do Impostor",
        imagetutorial:"ImageElephant",
        titletutorial:"Pare, Leia, \nJogue",
        texttutorial: "Chegou a hora de conhecer \nas regras do jogo. Leia \ncom cuidado e se prepare \npara partida")
}
