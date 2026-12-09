//
//  SourGummy.swift
//  AHA
//
//  Created by Juan Gabriel Borsacchi Marques on 30/11/26.
//


import SwiftUI

/// Maps semantic text styles to scalable Sour Gummy fonts.
extension Font {
    /// A weight of the Sour Gummy typeface, identified by its custom font name.
    enum SourGummyWeight: String {
        case thin = "SourGummy-Black_Thin"
        case extraLight = "SourGummy-Black_ExtraLight"
        case light = "SourGummy-Black_Light"
        case regular = "SourGummy-Black_Regular"
        case medium = "SourGummy-Black_Medium"
        case semiBold = "SourGummy-Black_SemiBold"
        case bold = "SourGummy-Black_Bold"
        case extraBold = "SourGummy-Black_ExtraBold"
        case black = "SourGummy-Black"
    }
    
    /// A display typography style for game headings outside the standard text styles.
    enum SourGummyCustomStyle {
        case display
    }
    
    /// Returns the custom display font, scaled relative to large title.
    static func sourGummy(
        _ style: SourGummyCustomStyle,
        weight: SourGummyWeight? = nil
    ) -> Font {
        switch style {
        case .display:
            let resolvedWeight = weight ?? .semiBold
            return .custom(resolvedWeight.rawValue, size: 38, relativeTo: .largeTitle)
        }
    }
    
    /// Returns the Sour Gummy face and base size for a semantic text style, respecting Dynamic
    /// Type.
    static func sourGummy(
        _ style: Font.TextStyle,
        weight: SourGummyWeight? = nil
    ) -> Font {
        let size: CGFloat = switch style {
        case .largeTitle: 31
        case .title: 28
        case .title2: 22
        case .title3: 20
        case .headline, .body: 17
        case .callout: 16
        case .subheadline: 15
        case .footnote: 13
        case .caption: 12
        case .caption2: 11
        @unknown default: 17
        }
        
        let defaultWeight: SourGummyWeight = switch style {
        case .largeTitle, .title, .title2: .bold
        case .headline, .title3: .regular
        default: .regular
        }
        
        let resolvedWeight = weight ?? defaultWeight
        
        return .custom(resolvedWeight.rawValue, size: size, relativeTo: style)
    }
}
