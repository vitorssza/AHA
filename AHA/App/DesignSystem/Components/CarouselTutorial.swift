//
//  RulesScreen.swift
//  AHA
//
//  Created by Joice Cardoso on 02/12/26.
//

import SwiftUI

struct CarouselTutorial: View {
    
    let carousel: [TutorialGames]
    
    init(carousel: [TutorialGames]) {
        self.carousel = carousel
        
        UIPageControl.appearance().currentPageIndicatorTintColor = .button
        UIPageControl.appearance().pageIndicatorTintColor = .lightGray
    }
    
    var body: some View {
        
        VStack {
            TabView {
                CarouselFirstView()
                ForEach(carousel) { listas in
                    VStack (alignment: .leading){
                        
                        Text (listas.jogonome)
                            .font (.custom("Sour Gummy", size: 16))
                            .fontWeight(.medium)
                            .foregroundStyle(.button)
                            .textCase(.uppercase)
                            .padding(.bottom, 10)
                        
                        Text(listas.title)
                            .font (.custom("Sour Gummy", size: 50))
                            .fontWeight(.semibold)
                            .foregroundStyle(.white)
                            .padding(.bottom, 8)
                        
                        Text(listas.description)
                            .font(.system(size: 20))
                            .fontWeight(.medium)
                            .multilineTextAlignment(.leading)
                            .padding(.bottom)
                        
                        Image(listas.image)
                            .resizable()
                            .scaledToFit()
                            .frame (maxWidth: 280)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.bottom)
                        
                        Spacer()
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.leading, 8)
                    .padding(.horizontal, 24)
                }
            }
            .tabViewStyle(.page)
            .ignoresSafeArea()
        }
    }
}

#Preview {
    CarouselTutorial(carousel: ImpostorModel.tutorialSteps)
}
