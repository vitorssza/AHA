//
//  MimicoPerson.swift
//  AHA
//
//  Created by Vitor Silva Souza on 06/12/26.
//

import SwiftUI

/// An illustrated prompt displaying the word to be acted out.
struct MimicoPerson: View {
    let word: String
    
    var body: some View {
        
        VStack {
            
            Image("mimicaPerson")
                .resizable()
                .scaledToFit()
            
                .overlay {
                    GeometryReader { proxy in
                        VStack(spacing: 0) {
                            Spacer()
                                .frame(height: proxy.size.height * 0.70)
                            
                            Text(word.uppercased())
                                .font(.sourGummy(.display, weight: .semiBold))
                                .foregroundStyle(.black)
                                .multilineTextAlignment(.center)
                                .lineLimit(2)
                                .minimumScaleFactor(0.25)
                                .frame(
                                    maxWidth: proxy.size.width * 0.70,
                                    maxHeight: proxy.size.height * 0.22,
                                    alignment: .top
                                )
                            
                            Spacer(minLength: 0)
                        }
                        .frame(width: proxy.size.width, height: proxy.size.height)
                    }
                }
                .padding(.horizontal)
            
        }
    }
}

#Preview {
    MimicoPerson(word: "Andar")
}
