//
//  CoordinatorRoutes.swift
//  AHA
//
//  Created by Pedro Henrique Hossaka Teruel on 30/11/26.
//
import Foundation

    /// A destination in the home navigation stack.
    ///
    /// A catalog detail route carries the selected game’s presentation data.
    enum AppRouter: Hashable {
        case home
        case catalog
        case createRoom
        case searchRoom
        case impostorGame
        case whoamiGame
        case mimicGame
        case gameSession
        case playAgain
        case catalogGame(GameInfo)
    }
