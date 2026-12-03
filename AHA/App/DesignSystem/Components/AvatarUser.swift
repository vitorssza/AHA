//
//  AvatarUser.swift
//  AHA
//
//  Created by Vitor Silva Souza on 02/12/26.
//

import SwiftUI

struct AvatarUser: View {
    @Binding var username: String
    @Binding var selectedIcon: ProfileIcon
    @State private var isShowAvatarSheet: Bool = false
    
    var body: some View {
        VStack(spacing: 16) {
            
            Button {
                isShowAvatarSheet = true
            } label: {
                Image(selectedIcon.rawValue)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(.gray)
                    .clipped()
            }
            .buttonStyle(.plain)
            
            HStack {
                TextField(
                    "",
                    text: $username,
                    prompt: Text("Insira seu nome").foregroundStyle(.black)
                )
                .font(.sourGummy(.callout))
                .foregroundStyle(.black)
                .multilineTextAlignment(.center)
                
                Image(systemName: "pencil.line")
                    .foregroundStyle(.black)
            }
        }
        .padding(12)
        .frame(width: 230, height: 270)
        .background(Color.white)
        .clipped()
        .sheet(isPresented: $isShowAvatarSheet) {
            AvatarSheetView(selectedIcon: $selectedIcon)
                .presentationDetents([.medium])
                .presentationBackground(.black)
                .preferredColorScheme(.dark)
                .presentationDragIndicator(.visible)
        }
    }
}

#Preview {
    AvatarUser(username: .constant(""), selectedIcon: .constant(.bunny))
}
