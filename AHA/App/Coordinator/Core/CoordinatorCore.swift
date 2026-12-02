//
//  CoordinatorCore.swift
//  AHA
//
//  Created by Pedro Henrique Hossaka Teruel on 30/11/26.
//

import Foundation
import SwiftUI
import Observation

@Observable
final class CoordinatorCore: CoordinatorProtocol{
    
    var path: [AppRouter] = []
    
    func push (_ route: AppRouter){
        path.append(route)
    }
    
    func pop(){
        if !path.isEmpty{
            path.removeLast()
        }
    }
    
    func popToRoot(){
        path.removeAll()
    }

    func build(_ route: AppRouter) -> AppRouter {
        route
    }
}
