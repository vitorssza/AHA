//
//  ProfileIcon.swift
//  AHA
//
//  Created by Juan Gabriel Borsacchi Marques on 02/12/26.
//


// Arquivo: ProfileIcon.swift
import Foundation

enum ProfileIcon: String, CaseIterable, Identifiable, Codable {
    case aligator = "AligatorIcon"
    case bunny = "BunnyIcon"
    case dog = "DogIcon"
    case elephant = "ElephantIcon"
    case pigeon = "PigeonIcon"
    case raven = "RavenIcon"
    
    var id: String { self.rawValue }
}
