//
//  ProfileIcon.swift
//  AHA
//
//  Created by Juan Gabriel Borsacchi Marques on 02/12/26.
//

import Foundation

/// An avatar choice whose raw value is the asset name stored in a player profile.
enum ProfileIcon: String, CaseIterable, Identifiable, Codable {
    case aligator = "avatarAligator"
    case bunny = "avatarBunny"
    case dog = "avatarDog"
    case elephant = "avatarElephant"
    case pigeon = "avatarPigeon"
    case raven = "avatarRaven"
    
    var id: String { self.rawValue }
}
