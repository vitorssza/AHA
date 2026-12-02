//
//  SessionPhase.swift
//  AHA
//
//  Created by Vitor Silva Souza on 02/12/26.
//

import Foundation

public enum SessionPhase: Codable, Hashable, Sendable {
    case lobby
    case playing(gameIndex: Int)
    case finished
}
