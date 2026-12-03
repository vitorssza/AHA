//
//  CardIcon.swift
//  AHA
//
//  Created by Juan Gabriel Borsacchi Marques on 02/12/26.
//

import SwiftUI

struct CardIcon: View {
    var icon: String
    var body: some View {
        HStack{
            Image(icon)
        }
    }
}

#Preview {
    CardIcon()
}
