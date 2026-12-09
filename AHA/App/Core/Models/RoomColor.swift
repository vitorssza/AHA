//
//  RoomColor.swift
//  AHA
//
//  Created by Juan Gabriel Borsacchi Marques on 03/12/26.
//

import SwiftUI

/// A player’s assigned palette color, with a serializable asset name and a Portuguese display
/// label.
public enum RoomColor: String, CaseIterable, Codable, Hashable, Sendable {
    case pink = "Pink"
    case purple = "Purple"
    case coral = "Coral"
    case orange = "Orange"
    case green = "Green"
    case yellow = "Yellow"
    case teal = "Teal"
    case skyBlue = "SkyBlue"
    var color: Color {
        Color(rawValue)
    }
    
    var displayName: String {
        switch self {
        case .pink:    return "Rosa"
        case .purple:  return "Roxo"
        case .coral:   return "Coral"
        case .orange:  return "Laranja"
        case .green:   return "Verde"
        case .yellow:  return "Amarelo"
        case .teal:    return "Turquesa"
        case .skyBlue: return "Azul"
        }
    }
}
