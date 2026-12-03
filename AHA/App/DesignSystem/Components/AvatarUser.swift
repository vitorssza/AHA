//
//  AvatarUser.swift
//  AHA
//
//  Created by Vitor Silva Souza on 02/12/26.
//


import SwiftUI

struct AvatarUser: View {
    @State private var username: String = ""
    
    @State private var isShowAvatarSheet: Bool = false
    
    var imageavatar: String = "defaultAvatar"
    
    var body: some View {
        VStack(spacing: 16) {
            
            Button {
                isShowAvatarSheet = true
            } label: {
                Image(imageavatar)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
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
            .padding(.vertical, 8)
        }
        .padding()
        .frame(width: 270, height: 270)
        .background(Color.white)
        .clipped()
        .sheet(isPresented: $isShowAvatarSheet) {
            
        }
    }
}

#Preview {
    AvatarUser()
}

