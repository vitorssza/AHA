//
//  CardIcon.swift
//  AHA
//
//  Created by Juan Gabriel Borsacchi Marques on 02/12/26.
//

//
//  CardIcon.swift
//  AHA
//
//  Created by Juan Gabriel Borsacchi Marques on 02/12/26.
//

import SwiftUI

struct CardIcon: View {
    let iconName: String
    let backgroundColor: Color
    var isSelected: Bool = false
    var size: CGFloat = 93

    var body: some View {
        Image(iconName)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .background(backgroundColor)
            .overlay(
                Rectangle()
                    .stroke(.white, lineWidth: 5)
            )
            .padding(4)
            .overlay(
                Rectangle()
                    .stroke(isSelected ? .gray : .clear, lineWidth: 1)
            )
            .overlay(alignment: .topTrailing) {
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title3)
                        .foregroundStyle(.white, Color("ButtonColor"))
                        .offset(x: 6, y: -6)
                }
            }
    }
}
