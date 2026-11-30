//
//  CoordinatorProtocol.swift
//  AHA
//
//  Created by Pedro Henrique Hossaka Teruel on 30/11/26.
//

import Foundation

protocol CoordinatorProtocol{
    associatedtype Route : Hashable
    
    func push(_ route: AppRouter)
    func pop()
    func popToRoot()
    
    func build(_ route:AppRouter) -> Route
}
