//
//  AvatarSheetView.swift
//  AHA
//
//  Created by Vitor Silva Souza on 03/12/26.
//

import SwiftUI

/// The profile sheet for selecting and confirming a player avatar.
struct AvatarSheetView: View {
    @Binding var selectedIcon: ProfileIcon
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack {
            Text("Escolha seu avatar")
                .fontWeight(.semibold)
            
            CardArrangement(
                isInRoom: false,
                selectedIcon: $selectedIcon,
                players: []
            )
            
            CustomButton(
                title: "Confirmar",
                backgroundColor: Color("colorButtonPrimary"),
                foregroundColor: .white,
                fontStyle: .title3,
                isFullWidth: true,
                action: { dismiss() }
            )
            .padding(.horizontal, 85)
            .padding(.top)
        }
    }
}
