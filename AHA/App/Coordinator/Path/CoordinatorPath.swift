//
//  CoordinatorPath.swift
//  AHA
//
//  Created by Pedro Henrique Hossaka Teruel on 30/11/26.
//

import Foundation
import SwiftUI
import Observation

/// The observable stack of destinations shared by the home screen and its descendants Views.
///
/// The last route is the visible destination above the root.
@Observable
final class CoordinatorPath: CoordinatorProtocol{
    
    var path: [AppRouter] = []
    
    /// func push adds a destination at the top of the navigation stack with append.
    func push (_ route: AppRouter){
        path.append(route)
    }
    
    /// func pop removes the current destination when the navigation stack contains a route with removeLast.
    /// we used it for back buttons.
    func pop(){
        if !path.isEmpty{
            path.removeLast()
        }
    }
    
    /// func popToRoot clears all pushed destinations and returns to the root screen with removeAll.
    func popToRoot(){
        path.removeAll()
    }

    /// func build resolves an app route to the coordinator’s route value.
    func build(_ route: AppRouter) -> AppRouter {
        route
    }
}
