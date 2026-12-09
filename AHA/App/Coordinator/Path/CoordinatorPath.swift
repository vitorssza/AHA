//
//  CoordinatorPath.swift
//  AHA
//
//  Created by Pedro Henrique Hossaka Teruel on 30/11/26.
//

import Foundation
import SwiftUI
import Observation

/// The observable stack of destinations shared by the home screen and its descendants.
///
/// The last route is the visible destination above the root.
@Observable
final class CoordinatorPath: CoordinatorProtocol{
    
    var path: [AppRouter] = []
    
    /// Adds a destination at the top of the navigation stack.
    func push (_ route: AppRouter){
        path.append(route)
    }
    
    /// Removes the current destination when the navigation stack contains a route.
    func pop(){
        if !path.isEmpty{
            path.removeLast()
        }
    }
    
    /// Clears all pushed destinations and returns to the root screen.
    func popToRoot(){
        path.removeAll()
    }

    /// Resolves an app route to the coordinator’s route value.
    func build(_ route: AppRouter) -> AppRouter {
        route
    }
}
