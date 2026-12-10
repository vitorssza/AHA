//
//  GuestRoom.swift
//  AHA
//
//  Created by Juan Gabriel Borsacchi Marques on 30/11/26.
//

import SwiftUI

/// A placeholder guest room screen that displays the room background.
struct GuestRoom: View {
    var body: some View {
        ZStack {
            Color("BackgroundColor")
                .noise(opacity: 0.1)
                .ignoresSafeArea()
            
        }
    }
}

#Preview {
    GuestRoom()
}
