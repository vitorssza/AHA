//
//  GameSlotCard.swift
//  AHA
//
//  Created by Pedro Henrique Hossaka Teruel on 02/12/26.
//

import SwiftUI

struct GameSlotCard: View{
    let num: Int
    var scheduledGame: GameSchedule? = nil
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
                        .strokeBorder(scheduledGame == nil ? .white : Color(.button), lineWidth: 2)                    }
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
                        if let scheduledGame {
                            VStack {
                                Text(scheduledGame.title)
                                    .font(.sourGummy(.caption))
                                    .foregroundStyle(.white)
                                    .multilineTextAlignment(.center)
                                    .lineLimit(3)
                                
                                Text("\(scheduledGame.rounds) \(scheduledGame.theme)")
                                    .font(.caption2)
                                    .foregroundStyle(.white.opacity(0.75))
                                    .lineLimit(1)
                            }
                            .padding(8)
                        } else {
                            
                            Image(systemName: "plus")
                                .font(.title2)
                                .fontWeight(.heavy)
                                .foregroundStyle(.white)
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(scheduledGame?.title ?? "Adicionar jogo \(num)")
            }
            .frame(maxWidth: .infinity)
        }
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
