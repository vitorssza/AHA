//
//  GameData.swift
//  AHA
//
//  Created by Pedro Henrique Hossaka Teruel on 07/12/26.
//

import Foundation

struct GameData {
    
    static let allGames: [GameInfo] = [
        impostor,
        whoAmI,
        mimic
    ]

    static let impostor = GameInfo(

        gameType: "Jogo de Blefe",
        gameName: "Impostor",
        gameDescription: "Confie nas pistas.\nDesconfie de todos.",
        gameCardImg: "ImpostorCard",
        backgroundColor: .cardPink,

        introductionTitle: "Uma palavra. Um impostor.",
        introductionDescription: "Descubra quem é o impostor sem revelar a palavra secreta.",

        steps: [
            GameStep(
                title: "Veja a sua palavra",
                description: "Todos recebem a mesma palavra, menos o impostor, que não sabe qual é.",
                icon: "envelope"
            ),

            GameStep(
                title: "Dê pistas sem se entregar",
                description: "Na sua vez, faça uma pergunta que te ajude a identificar o impostor entre o grupo.",
                icon: "questionmark.message"
            ),

            GameStep(
                title: "Conversem e votem",
                description: "Debatam as suspeitas e votem em quem parece ser o impostor.",
                icon: "bubble.left.and.text.bubble.right"
            )
        ],

        tip: "Não dê pistas tão óbvias sobre a palavra secreta."
    )
    
    static let whoAmI = GameInfo(

        gameType: "Jogo do Adivinha",

        gameName: "Quem sou eu?",

        gameDescription: "Descubra quem são\nas pessoas.",

        gameCardImg: "WhoAmICard",

        backgroundColor: .cardPurple,

        introductionTitle: "Uma palavra. Muitas perguntas.",

        introductionDescription: "Descubra qual personagem, pessoa ou objeto está com você fazendo perguntas e reunindo pistas.",

        steps: [
            GameStep(
                title: "Descubra sua identidade",
                description: "Os outros jogadores recebem quem você é, mas você não.",
                icon: "envelope"
            ),

            GameStep(
                title: "Faça perguntas",
                description: "Na sua vez, faça uma pergunta que te ajude identificar quem você é.",
                icon: "questionmark.message"
            ),

            GameStep(
                title: "Arrisque seu palpite",
                description: "Quando achar que descobriu sua identidade, seu palpite! Se acertar, você vence a rodada.",
                icon: "bubble.left.and.text.bubble.right"
            )
        ],

        tip: "Tente as características gerais antes de tentar descobrir os detalhes."
    )
    
    static let mimic = GameInfo(

        gameType: "Jogo do Adivinha",

        gameName: "Jogo da mímica",

        gameDescription: "Confie nas pistas.\nDesconfie de todos.",

        gameCardImg: "MimicCard",

        backgroundColor: .cardBlue,

        introductionTitle: "Uma palavra. Muitos gestos.",

        introductionDescription: "Descubra a palavra secreta interpretando-a com gestos e movimentos, sem usar a voz.",

        steps: [
            GameStep(
                title: "Descubra sua palavra",
                description: "Veja a sua palavra. Não deixe os outros jogadores descubram antes da hora!",
                icon: "envelope"
            ),

            GameStep(
                title: "Faça a mímica",
                description: "Use gestos para dar pistas. Atenção: falar, escrever ou apontar objetos está proibido!",
                icon: "figure.dance"
            ),

            GameStep(
                title: "Adivinhe e pontue",
                description: "Outros jogadores tentam descobrir antes que o tempo acabe. Se acertar ganha.",
                icon: "bubble.left.and.exclamationmark.bubble.right"
            )
        ],

        tip: "Solte a criatividade! Às vezes, o gesto mais inesperado é a melhor pista."
    )
}


