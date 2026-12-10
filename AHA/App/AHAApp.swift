//
//  AHAApp.swift
//  AHA
//
//  Created by Vitor Silva Souza on 30/11/26.
//

import SwiftUI

/// The app entry point that plays the splash screen video before opening the home screen.
@main
struct AHAApp: App {
    @State private var isLoading = true
    
    var body: some Scene {
        WindowGroup {
            ZStack {
                if isLoading {
                    SplashScreenView {
                        isLoading = false
                    }
                    .transition(.opacity)
                } else {
                    HomeView()
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.35), value: isLoading)
        }
    }
}
