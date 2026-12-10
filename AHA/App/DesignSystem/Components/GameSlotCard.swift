//
//  GameSlotCard.swift
//  AHA
//
//  Created by Pedro Henrique Hossaka Teruel on 02/12/26.
//

import SwiftUI

/// A numbered schedule slot that shows its configured game or offers an empty slot for editing.
struct GameSlotCard: View{
    let num: Int
    var scheduledGame: GameSchedule? = nil
    let action: () -> Void
    
    var body: some View{
        VStack(spacing: 28){
            Text("Jogo \(num)")
                .font(.sourGummy(.callout))
                .foregroundStyle(Color(.colorButtonPrimary))
            Button(action: action) {
                RoundedRectangle(cornerRadius: 16)
                    .fill(scheduledGame == nil ? .black : .clear)
                    .overlay {
                        if scheduledGame == nil {
                            RoundedRectangle(cornerRadius: 16)
                                .strokeBorder(.white, lineWidth: 2)
                        }
                    }
                    .transformEffect(
                        CGAffineTransform(
                            a: 1,
                            b: -0.05,
                            c: -0.035,
                            d: 1,
                            tx: 3,
                            ty: CGFloat((10 - num * 3))
                        )
                    )
                    .aspectRatio(0.6, contentMode: .fit)
                    .overlay {
                        if let scheduledGame {
                            Image(slotAssetName(for: scheduledGame.idGame))
                                .resizable()
                                .scaledToFit()
                                .scaleEffect(1.20)
                                .offset(y: CGFloat(10 - num * 3))
                                .allowsHitTesting(false)
                        } else {
                            Image(systemName: "plus")
                                .font(.title2)
                                .fontWeight(.heavy)
                                .foregroundStyle(.white)
                        }
                    }
                    .contentShape(Rectangle())
                    .accessibilityLabel(scheduledGame?.title ?? "Adicionar jogo \(num)")
            }
            .buttonStyle(.plain)
            .frame(maxWidth: .infinity)
        }
    }
    
    private func slotAssetName(for gameID: GameID) -> String {
        switch gameID {
        case .whoAmI: return "cardSlotWhoAmI"
        case .impostor: return "cardSlotImpostor"
        case .mimic: return "cardSlotMimic"
        }
    }
}

#Preview {
    HStack(spacing: 12) {
        GameSlotCard(num: 1, scheduledGame: GameSchedule(idGame: .whoAmI), action: {})
        GameSlotCard(num: 2, scheduledGame: GameSchedule(idGame: .mimic), action: {})
        GameSlotCard(num: 3, scheduledGame: GameSchedule(idGame: .impostor), action: {})
    }
    .padding(32)
    .frame(maxHeight: .infinity)
    .background(.black)
}
