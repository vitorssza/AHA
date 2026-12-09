//
//  GameBackground.swift
//  AHA
//
//  Created by Juan Gabriel Borsacchi Marques on 07/12/26.
//

import SwiftUI

/// A textured game backdrop with a sloping boundary between the dark upper area and white lower
/// area.
struct GameBackground: View {
    var leftSplitRatio: CGFloat = 0.53
    var rightSplitRatio: CGFloat = 0.45
    var lineOffset: CGFloat = 6

    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            let yLeft = h * leftSplitRatio
            let yRight = h * rightSplitRatio

            ZStack {
                // Metade inferior branca
                Color.white

                // Metade superior escura inclinada
                Path { path in
                    path.move(to: .zero)
                    path.addLine(to: CGPoint(x: w, y: 0))
                    path.addLine(to: CGPoint(x: w, y: yRight))
                    path.addLine(to: CGPoint(x: 0, y: yLeft))
                    path.closeSubpath()
                }
                .fill(Color("BackgroundColor"))

                Path { path in
                    path.move(to: CGPoint(x: 0, y: yLeft + lineOffset))
                    path.addLine(to: CGPoint(x: w, y: yRight + lineOffset))
                }
                .stroke(.black, lineWidth: 2)
            }
            .noise(opacity: 0.12)
        }
        .ignoresSafeArea()
    }
}

/// Supplies the shared backdrop for game screens.
extension View {
    /// Places the shared textured, split-color game background behind this view.
    func gameBackground() -> some View {
        ZStack {
            GameBackground()
            self
        }
    }
}

#Preview {
    Color.clear
        .gameBackground()
}
