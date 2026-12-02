//
//  AvatarUser.swift
//  AHA
//
//  Created by Vitor Silva Souza on 02/12/26.
//


import SwiftUI

struct AvatarUser: View {
    @State private var username: String = ""
    var imageavatar: String = "defaultAvatar"
    
    var body: some View {
            ZStack {
                
                VStack(spacing: 16) {
                    
                    Image(imageavatar)
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity)
                        .clipped()
                    
                    HStack {
                        TextField("", text: $username, prompt: Text("Insira seu nome").foregroundStyle(.black))
                            .font(.sourGummy(.callout))
                            .foregroundStyle(.black)
                            .multilineTextAlignment(.center)
                        
                        Image(systemName: "pencil.line")
                            .foregroundStyle(.black)
                    }
                    .padding(.vertical, 8)
                }
                .padding()
                .background(Color.white)
            }
            .frame(width: 270, height: 270)
        }
}

#Preview {
    AvatarUser()
}

