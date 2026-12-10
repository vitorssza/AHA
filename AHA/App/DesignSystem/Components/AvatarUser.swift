//
//  AvatarUser.swift
//  AHA
//
//  Created by Vitor Silva Souza on 02/12/26.
//

import SwiftUI

/// The home profile control for editing the player name and choosing an avatar.
struct AvatarUser: View {
    @Binding var username: String
    @Binding var selectedIcon: ProfileIcon
    @State private var isShowAvatarSheet: Bool = false
    @FocusState private var isNameFocused: Bool
    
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
                    prompt: isNameFocused ? nil : Text("Insira seu nome").foregroundStyle(.black)
                )
                .focused($isNameFocused)
                .font(.sourGummy(.callout))
                .foregroundStyle(.black)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: true, vertical: false)
                .frame(minWidth: 8)
                .padding(.bottom, 2)
                
                if username.isEmpty {
                    Button {
                        isNameFocused = true
                    } label: {
                        Image(systemName: "pencil.line")
                            .foregroundStyle(.black)
                    }
                    
                    .buttonStyle(.plain)
                }
            }
            .contentShape(Rectangle())
            .onTapGesture {
                isNameFocused = true
            }
        }
        .padding()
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
    AvatarUser(username: .constant(""), selectedIcon: .constant(.dog))
}
