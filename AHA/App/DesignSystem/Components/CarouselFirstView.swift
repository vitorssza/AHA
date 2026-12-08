//
//  CarouselFirstView.swift
//  AHA
//
//  Created by Joice Cardoso on 07/12/26.
//

import SwiftUI

struct CarouselFirstView: View {
    var gameTitle: String = "JOGO DO IMPOSTOR"

    var body: some View {
        ZStack {
            Color.white
                .ignoresSafeArea()

            VStack(alignment: .leading) {
                Text(gameTitle)
                    .font(.custom("Sour Gummy", size: 16))
                    .fontWeight(.medium)
                    .foregroundStyle(.button)
                    .textCase(.uppercase)
                    .padding(.bottom, 10)

                Text("Pare, Leia e Jogue")
                    .font(.custom("Sour Gummy", size: 50))
                    .fontWeight(.semibold)
                    .foregroundStyle(.black)
                    .padding(.bottom, 8)

                Text("Chegou a hora de conhecer as regras do jogo. Leia com cuidado e se prepare para partida.")
                    .font(.system(size: 20))
                    .fontWeight(.medium)
                    .foregroundStyle(.black)
                    .multilineTextAlignment(.leading)
                    .padding(.bottom, 40)

                Image("elefante")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 280)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.bottom)

                Spacer()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 64)
            .padding(.leading, 8)
            .padding(.horizontal, 24)
        }
    }
}

#Preview {
    CarouselFirstView()
}
