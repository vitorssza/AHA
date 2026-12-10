//
//  CoordinatorRoutes.swift
//  AHA
//
//  Created by Pedro Henrique Hossaka Teruel on 30/11/26.
//
import Foundation

/// A destination in the app’s home navigation stack.
///
/// `CoordinatorPath` stores these routes in navigation order. When a route
/// is pushed, `HomeView` presents its corresponding screen.
///
/// The routes identify a screen by themselves. The `catalogGame(_:)` route
/// also carries the selected `GameInfo` so the detail screen can display
/// that game’s rules and instructions.
    enum AppRouter: Hashable {
//        case home
        case catalog
        case createRoom
        case searchRoom
//        case impostorGame
//        case whoamiGame
//        case mimicGame
//        case gameSession
//        case playAgain
        case catalogGame(GameInfo)
    }


