//
//  AvatarUser.swift
//  AHA
//
//  Created by Vitor Silva Souza on 02/12/26.
//


import SwiftUI

struct AvatarUser: View {
    @Binding var username: String
    var imageavatar: String = "defaultAvatar"
    
    var body: some View {
        VStack(spacing: 16) {
            Image(imageavatar)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipped()
            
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
    }
}

#Preview {
    AvatarUser(username: .constant(""))
}

