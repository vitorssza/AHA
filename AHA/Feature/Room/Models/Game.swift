//
//  Game.swift
//  AHA
//
//  Created by Pedro Henrique Hossaka Teruel on 30/11/26.
//


import Foundation

struct Game: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
}
