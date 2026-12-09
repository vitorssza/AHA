//
//  ListRoom.swift
//  AHA
//
//  Created by Juan Gabriel Borsacchi Marques on 03/12/26.
//

import SwiftUI

/// A search result that identifies an advertised room and offers the action to join it.
struct ListRoom: View {
    let roomName: String
    var icon: ProfileIcon = .dog
    var backgroundColor: Color = .gray
    var onJoin: () -> Void = {}
    
    var body: some View {
            HStack(alignment: .center, spacing: 12) {
                CardIcon(
                    iconName: icon.rawValue,
                    backgroundColor: backgroundColor,
                    size: 69
                )
                Text("Sala de \n" + roomName)
                    .font(.sourGummy(.title3))
                    .foregroundStyle(.black)
                Spacer()
                CustomButton(
                    title: "Entrar",
                    backgroundColor: Color("ButtonColor"),
                    foregroundColor: .white,
                    fontStyle: .callout,
                    isFullWidth: false,
                    action: onJoin
                )
            }
            .padding()
            .background(.backgroundListItem)
            .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}
#Preview {
    ZStack {
        Color("BackgroundColor")
            .ignoresSafeArea()
        VStack(spacing: 12) {
            ListRoom(roomName: "Pedro Teruel", icon: .dog, backgroundColor: RoomColor.yellow.color)
            ListRoom(roomName: "Juan", icon: .pigeon, backgroundColor: RoomColor.teal.color)
        }
        .padding()
    }
}
