//
//  Tutorial.swift
//  AHA
//
//  Created by Joice Cardoso on 03/12/26.
//
import Foundation

struct TutorialModel: Identifiable {
    let id = UUID()

    let tagjogo: String
    let imagetutorial: String
    let titletutorial: String
    let texttutorial: String
}


let tutoriais: [TutorialModel] = [

    TutorialModel(
        tagjogo: "Jogo do Impostor",
        imagetutorial: "ImageElephant",
        titletutorial: "Pare, Leia,\nJogue",
        texttutorial: "Chegou a hora de conhecer as regras do jogo."
    ),

    TutorialModel(
        tagjogo: "Jogo do Impostor",
        imagetutorial: "TutImp1",
        titletutorial: "Veja a sua \npalavra",
        texttutorial: "Todos recebem a mesma \npalavra, menos o impostor, \nque não sabe qual é."
    ),
    
    TutorialModel(
        tagjogo: "Jogo do Impostor",
        imagetutorial: "TutImp2",
        titletutorial: "Dê pistas \nsem entregar\no seu papel",
        texttutorial: "Na sua vez, faça uma pergunta que \nte ajude identificar o impostor \nentre o grupo."
    ),
    
    TutorialModel(
        tagjogo: "Jogo do Impostor",
        imagetutorial: "TutImp3",
        titletutorial: "Conversem\ne votem",
        texttutorial: "Debatam as suspeitas\ne votem em quem\nparece ser o impostor.."
    )
]
