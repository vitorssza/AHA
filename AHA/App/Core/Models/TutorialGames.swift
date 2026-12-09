//
//  TutorialGames.swift
//  AHA
//
//  Created by Vitor Silva Souza on 06/12/26.
//

import Foundation

/// One illustrated instruction in a game’s tutorial carousel.
struct TutorialGames: Identifiable {
    let id = UUID()
    let jogonome: String
    let title: String
    let description: String
    let image: String
}
