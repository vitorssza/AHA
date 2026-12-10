//
//  GameInfo.swift
//  AHA
//
//  Created by Pedro Henrique Hossaka Teruel on 07/12/26.
//

import SwiftUI

/// A single instruction in a game's catalog guide.
///
/// The title names the action, the description explains it to the player, and the icon identifies it visually.
struct GameStep: Hashable {
    let title: String
    let description: String
    let icon: String
}

/// The catalog card displays the game's category, name, short description, artwork, and background color. When a player selects the card, the catalog route carries this same value to the detail screen, which presents the introduction, the ordered instructions, and a gameplay tip.
struct GameInfo: Hashable {
    
    let gameType: String
    let gameName: String
    let gameDescription: String
    let gameCardImg: String
    let backgroundColor: Color
    let introductionTitle: String
    let introductionDescription: String
    let steps: [GameStep]
    let tip: String
}
