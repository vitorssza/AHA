//
//  CarouselTutorial.swift
//  AHA
//
//  Created by Vitor Silva Souza on 06/12/26.
//

import SwiftUI

struct CarouselTutorial: View {
    let steps: [TutorialGames]
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            TabView {
                ForEach(steps) { step in
                    VStack(spacing: 20) {
                        Image(step.image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 240)

                        Text(step.title)
                            .font(.title2.bold())
                            .multilineTextAlignment(.center)

                        Text(step.description)
                            .font(.body)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    .padding()
                }
            }
            .tabViewStyle(.page)
        }
    }
}

#Preview {
    CarouselTutorial(steps: MimicaModel.tutorialSteps)
}
