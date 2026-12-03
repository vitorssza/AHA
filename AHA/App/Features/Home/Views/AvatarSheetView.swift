//
//  AvatarSheetView.swift
//  AHA
//
//  Created by Vitor Silva Souza on 03/12/26.
//

import SwiftUI

struct AvatarSheetView: View {
    @Binding var selectedIcon: ProfileIcon
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack {
            Text("Escolha seu avatar")
            
            CardArrangement(
                isInRoom: false,
                selectedIcon: $selectedIcon,
                players: []
            )
            
            Button("Confirmar") {
                dismiss()
            }
            .buttonStyle(.borderedProminent)
            .padding(.top)
        }
    }
}

#Preview {
    AvatarUser()
}
