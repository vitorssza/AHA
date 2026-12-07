//
//  GameInfo.swift
//  AHA
//
//  Created by Pedro Henrique Hossaka Teruel on 07/12/26.
//

import SwiftUI

struct GameStep: Hashable {
    let title: String
    let description: String
    let image: String
}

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
