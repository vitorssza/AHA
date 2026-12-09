//
//  GameInfo.swift
//  AHA
//
//  Created by Pedro Henrique Hossaka Teruel on 07/12/26.
//

import SwiftUI

/// One titled, illustrated instruction on a game’s catalog detail page.
struct GameStep: Hashable {
    let title: String
    let description: String
    let icon: String
}

/// The card and detail-page content for a catalog game.
///
/// The catalog route carries this value when the player selects a game.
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
