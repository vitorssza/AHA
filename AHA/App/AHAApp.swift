//
//  AHAApp.swift
//  AHA
//
//  Created by Vitor Silva Souza on 30/11/26.
//

import SwiftUI

/// The app entry point that opens the home screen when a window is created.
@main
struct AHAApp: App {
    var body: some Scene {
        WindowGroup {
            HomeView()
        }
    }
}
