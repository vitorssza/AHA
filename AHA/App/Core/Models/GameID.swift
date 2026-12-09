//
//  GameID.swift
//  AHA
//
//  Created by Pedro Henrique Hossaka Teruel on 30/11/26.
//

import Foundation

/// The kind of game a schedule entry runs.
///
/// Multiple entries can refer to the same kind within one session.
public enum GameID: String, Codable, CaseIterable, Hashable, Sendable {
    case whoAmI = "Jogo Quem Sou Eu?"
    case impostor = "Jogo Do Impostor"
    case mimic = "Jogo Da Mimica"
}
