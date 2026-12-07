//
//  MimicaModel.swift
//  AHA
//
//  Created by Vitor Silva Souza on 05/12/26.
//

import Foundation

enum MimicaModel {
    static let tutorialSteps: [TutorialGames] = [
        TutorialGames(
            jogonome: "QUEM SOU EU?",
            title: "Descubra sua palavra",
            description: "Veja a sua palavra. Não deixe os outros jogadores descubram antes da hora!",
            image: "codigo"),
        
        TutorialGames(
            jogonome: "QUEM SOU EU?",
            title: "Faça a mímica",
            description: "Use gestos para dar pistas. Atenção: falar, escrever ou apontar objetos está proibido!",
            image:"mimica"),
        
        TutorialGames(
            jogonome: "QUEM SOU EU?",
            title: "Adivinhe e pontue",
            description: "Outros jogadores tentam descobrir antes que o tempo acabe. Se acertar ganha.",
            image:"dialogo"),
    ]
}
