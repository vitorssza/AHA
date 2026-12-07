//
//  CoordinatorRoutes.swift
//  AHA
//
//  Created by Pedro Henrique Hossaka Teruel on 30/11/26.
//
import Foundation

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
