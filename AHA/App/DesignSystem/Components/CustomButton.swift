//
//  CustomButton.swift
//  AHA
//
//  Created by Juan Gabriel Borsacchi Marques on 30/11/26.
//

import SwiftUI

/// A configurable action button that displays a title using the supplied appearance and invokes its action when selected.
struct CustomButton: View {
    var title: String
    var backgroundColor: Color = Color("colorButtonPrimary")
    var foregroundColor: Color = .white
    var fontStyle: Font.TextStyle = .callout
    var isFullWidth: Bool = false
    var action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.sourGummy(fontStyle))
                .foregroundStyle(foregroundColor)
                .frame(maxWidth: isFullWidth ? .infinity : nil)
                .padding(.horizontal, isFullWidth ? 16 : 24)
                .padding(.vertical, isFullWidth ? 14 : 10)
                .background(backgroundColor)
                .clipShape(Capsule())
        }
    }
}

#Preview {
    CustomButton(title: "Entrar", backgroundColor: Color("colorButtonPrimary"), foregroundColor: .white, fontStyle: .callout, isFullWidth: false, action: {})
}
