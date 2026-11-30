//
//  Room.swift
//  AHA
//
//  Created by Pedro Henrique Hossaka Teruel on 30/11/26.
//

import Foundation

struct Room: Identifiable, Codable{
    var id = UUID()
    var hostName: String
    var players: [Player] = []
    var games: [Game?] = [nil, nil, nil]
    var isStarting: Bool = false
}

