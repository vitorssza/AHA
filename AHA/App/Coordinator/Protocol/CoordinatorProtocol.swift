//
//  CoordinatorProtocol.swift
//  AHA
//
//  Created by Pedro Henrique Hossaka Teruel on 30/11/26.
//

import Foundation

/// The navigation operations a coordinator provides for pushing routes, going back, and
/// returning to the root.
protocol CoordinatorProtocol{
    associatedtype Route : Hashable
    
    /// Adds a destination at the top of the navigation stack.
    func push(_ route: AppRouter)
    /// Removes the current destination when the navigation stack contains a route.
    func pop()
    /// Clears all pushed destinations and returns to the root screen.
    func popToRoot()
    
    /// Resolves an app route to the coordinator’s route value.
    func build(_ route:AppRouter) -> Route
}
