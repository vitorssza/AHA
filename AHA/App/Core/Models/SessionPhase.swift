//
//  SessionPhase.swift
//  AHA
//
//  Created by Vitor Silva Souza on 02/12/26.
//

import Foundation

/// The room’s progress from the lobby through a zero-based schedule index to the end of the
/// session.
public enum SessionPhase: Codable, Hashable, Sendable {
    case lobby
    case playing(gameIndex: Int)
    case finished
}
