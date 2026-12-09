//
//  ProfileIcon.swift
//  AHA
//
//  Created by Juan Gabriel Borsacchi Marques on 02/12/26.
//

import Foundation

/// An avatar choice whose raw value is the asset name stored in a player profile.
enum ProfileIcon: String, CaseIterable, Identifiable, Codable {
    case aligator = "AligatorIcon"
    case bunny = "BunnyIcon"
    case dog = "DogIcon"
    case elephant = "ElephantIcon"
    case pigeon = "PigeonIcon"
    case raven = "RavenIcon"
    
    var id: String { self.rawValue }
}
