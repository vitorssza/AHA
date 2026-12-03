//
//  RoomColor.swift
//  AHA
//
//  Created by Juan Gabriel Borsacchi Marques on 03/12/26.
//

import SwiftUI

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
}
