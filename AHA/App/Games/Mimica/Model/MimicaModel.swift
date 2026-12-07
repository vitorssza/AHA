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
            image: "defaultAvatar",
            title: "Veja a sua palavra",
            description: "Leia a palavra secreta na tela sem deixar os outros jogadores verem."
        ),
        TutorialGames(
            image: "MimicaTutorial2",
            title: "Use apenas gestos",
            description: "Faça mímicas para o grupo adivinhar. Não vale falar nem emitir sons."
        )
    ]
}
