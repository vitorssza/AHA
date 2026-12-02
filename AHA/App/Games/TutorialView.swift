//
//  RulesScreen.swift
//  AHA
//
//  Created by Joice Cardoso on 02/12/26.
//

import SwiftUI

struct TutorialView: View {
    
     let imagetutorial
    
    var body: some View {
        ZStack {
            Image ("ImageElephant")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            
            VStack (alignment: .leading){
                Text ("Pare, Leia, Jogue")
                    .font (.sourGummy(.title))

            }
        }
    }
}

#Preview {
    TutorialView()
}
