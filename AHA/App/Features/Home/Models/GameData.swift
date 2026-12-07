//
//  GameData.swift
//  AHA
//
//  Created by Pedro Henrique Hossaka Teruel on 07/12/26.
//

import Foundation

struct GameData {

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
                image: "ImpostorStep1"
            ),

            GameStep(
                title: "Dê pistas sem se entregar",
                description: "Na sua vez, faça uma pergunta que te ajude a identificar o impostor entre o grupo.",
                image: "ImpostorStep2"
            ),

            GameStep(
                title: "Conversem e votem",
                description: "Debatam as suspeitas e votem em quem parece ser o impostor.",
                image: "ImpostorStep3"
            )
        ],

        tip: "Não dê pistas tão óbvias sobre a palavra secreta."
    )
}
