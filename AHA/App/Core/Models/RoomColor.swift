//
//  RoomColor.swift
//  AHA
//
//  Created by Juan Gabriel Borsacchi Marques on 03/12/26.
//

import SwiftUI

/// A player’s assigned palette color, with a serializable asset name and a Portuguese display label.
public enum RoomColor: String, CaseIterable, Codable, Hashable, Sendable {
    case playerPink = "colorAccentPrimary"
    case playerPurple = "colorPlayerPurple"
    case playerCoral = "colorPlayerCoral"
    case playerOrange = "colorPlayerOrange"
    case playerGreen = "colorPlayerGreen"
    case playerYellow = "colorPlayerYellow"
    case playerTeal = "colorPlayerTeal"
    case playerSkyBlue = "colorPlayerBlue"
    var color: Color {
        Color(rawValue)
    }
    
    var displayName: String {
        switch self {
        case .playerPink:    return "Rosa"
        case .playerPurple:  return "Roxo"
        case .playerCoral:   return "Coral"
        case .playerOrange:  return "Laranja"
        case .playerGreen:   return "Verde"
        case .playerYellow:  return "Amarelo"
        case .playerTeal:    return "Turquesa"
        case .playerSkyBlue: return "Azul"
        }
    }
}
