//
//  RulesScreen.swift
//  AHA
//
//  Created by Joice Cardoso on 02/12/26.
//

import SwiftUI

/// The paged introduction and instructions for a game, with a completion action for leaving the
/// tutorial.
struct CarouselTutorial: View {
    let carousel: [TutorialGames]
    var onClose: () -> Void = {}
    
    @State private var currentPage: Int = 0
    
    init(carousel: [TutorialGames], onClose: @escaping () -> Void = {}) {
        self.carousel = carousel
        self.onClose = onClose
    }
    
    var body: some View {
        ZStack {
            Color("BackgroundColor")
                .ignoresSafeArea()
            
            TabView(selection: $currentPage) {
                CarouselFirstView(gameTitle: carousel.first?.jogonome ?? "")
                    .tag(0)
                
                ForEach(Array(carousel.enumerated()), id: \.element.id) { index, listas in
                    VStack(alignment: .leading) {
                        Text(listas.jogonome)
                            .font(.custom("Sour Gummy", size: 16))
                            .fontWeight(.medium)
                            .foregroundStyle(.button)
                            .textCase(.uppercase)
                            .padding(.bottom, 10)
                        
                        VStack(alignment: .leading, spacing: -60) {
                            ForEach(listas.title.components(separatedBy: "\n"), id: \.self) { line in
                                Text(line)
                            }
                        }
                        .font(.custom("Sour Gummy", size: 50))
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)
                        
                        //                        Text(listas.title)
                        //                            .font(.custom("Sour Gummy", size: 50))
                        //                            .fontWeight(.semibold)
                        //                            .foregroundStyle(.white)
                        //                            .padding(.bottom, 8)
                        
                        Text(listas.description)
                            .font(.body)
                            .fontWeight(.medium)
                            .foregroundStyle(.white)
                            .multilineTextAlignment(.leading)
                        
                        Image(listas.image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: 250, maxHeight: 250)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.top, 50)
                        
                        Spacer()
                        
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 64)
                    .padding(.horizontal, 24)
                    .tag(index + 1)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .ignoresSafeArea()
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 16) {
                HStack(spacing: 8) {
                    ForEach(0..<(carousel.count + 1), id: \.self) { index in
                        Circle()
                            .fill(currentPage == index ? Color(.button) : Color(uiColor: .lightGray))
                            .frame(width: 8, height: 8)
                    }
                }
                
                CustomButton(
                    title: "Sair do tutorial",
                    backgroundColor: Color(.button),
                    foregroundColor: .white,
                    fontStyle: .title3,
                    isFullWidth: true,
                    action: onClose
                )
                .padding(.horizontal, 85)
            }
            .padding(.bottom, 24)
        }
    }
}

#Preview {
    CarouselTutorial(carousel: ImpostorModel.tutorialSteps)
}

#Preview {
    CarouselTutorial(carousel: MimicaModel.tutorialSteps)
}

#Preview {
    CarouselTutorial(carousel: QuemSouModel.tutorialSteps)
}
