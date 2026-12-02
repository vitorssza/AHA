//
//  GameID.swift
//  AHA
//
//  Created by Pedro Henrique Hossaka Teruel on 30/11/26.
//

import Foundation

public enum GameID: String, Codable, CaseIterable, Hashable, Sendable {
    case whoAmI = "JogoQuemSouEu?"
    case impostor = "JogoDoImpostor"
    case mimic = "JogoDaMimica"
}
