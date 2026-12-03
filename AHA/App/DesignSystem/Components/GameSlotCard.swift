//
//  GameSlotCard.swift
//  AHA
//
//  Created by Pedro Henrique Hossaka Teruel on 02/12/26.
//

import SwiftUI

struct GameSlotCard: View{
    let num: Int
    let action: () -> Void
    
    var body: some View{
        VStack(spacing: 28){
            Text("Jogo \(num)")
                .font(.sourGummy(.callout))
                .foregroundStyle(Color(.button))
            Button(action: action){
                RoundedRectangle(cornerRadius: 16)
                    .fill(.black)
                    .overlay{
                        RoundedRectangle(cornerRadius: 16)
                            .strokeBorder(.white, lineWidth: 2)
                    }
                    .transformEffect(
                        CGAffineTransform(
                            a: 1,
                            b: -0.05,
                            c: -0.035,
                            d: 1,
                            tx: 3,
                            ty: CGFloat((10 - num*3))
                        )
                    )
                    .aspectRatio(0.6, contentMode: .fit)
                    .overlay {
                        Image(systemName: "plus")
                            .font(.title2)
                            .fontWeight(.heavy)
                            .foregroundStyle(.white)
                    }
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Adicionar jogo \(num)")
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {

    HStack(spacing: 12) {

        GameSlotCard(num: 1, action: {})
        GameSlotCard(num: 2, action: {})
        GameSlotCard(num: 3, action: {})
    }
    .padding(32)
    .frame(maxHeight: .infinity)
    .background(.black)
}
