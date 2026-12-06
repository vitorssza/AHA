//
//  MimicaModel.swift
//  AHA
//
//  Created by Vitor Silva Souza on 05/12/26.
//

import Foundation

struct MimicaRoundState: Codable, Hashable, Sendable {
    let round: Int
    let words: [UUID: String]
}

enum MimicaWordBank: Sendable {
    static let wordsByTheme: [String: [String]] = [
        "Geral": [
            "Andar de bicicleta", "Escovar os dentes", "Trocar uma lâmpada", "Pescar",
            "Tirar selfie", "Tocar bateria", "Costurar", "Pular corda",
            "Fazer malabarismo", "Regar plantas", "Passar roupa", "Corda bamba",
            "Cavar um buraco", "Pintar um quadro", "Dirigir carro", "Jogar boliche",
            "Abrir guarda-chuva", "Cortar cabelo", "Ninar um bebê", "Correr na esteira",
            "Tocar violão", "Acordar atrasado", "Escalar montanha", "Surfar",
            "Jogar basquete", "Fazer embaixadinha", "Andar de skate", "Remar caiaque",
            "Tirar foto analógica", "Fazer yoga", "Levantar peso", "Boxear",
            "Esquiar na neve", "Patinar no gelo", "Jogar tênis", "Arremessar dardo",
            "Fazer mágica", "Tocar piano", "Reger orquestra", "Dançar balé",
            "Dançar samba", "Cantar ópera", "Assoprar velas", "Abrir presente",
            "Fritar ovo", "Amassar pão", "Lavar louça", "Varrer a casa",
            "Passear com cachorro", "Dar banho no gato", "Ordenhar vaca", "Cavalgar",
            "Atirar com arco", "Mergulhar com snorkel", "Saltar de paraquedas", "Pilotar avião",
            "Consertar motor", "Serrar madeira", "Martelar prego", "Ler jornal"
        ],
        "Filmes": [
            "Titanic", "Homem-Aranha", "Harry Potter", "O Rei Leão",
            "Jurassic Park", "Matrix", "Star Wars", "Procurando Nemo",
            "Toy Story", "Batman", "Frozen", "Shrek",
            "Piratas do Caribe", "Tubarão", "Rocky", "Os Incríveis",
            "Monstros S.A.", "Kung Fu Panda", "Indiana Jones", "E.T.",
            "De Volta para o Futuro", "Carros", "Divertida Mente", "Meu Malvado Favorito",
            "A Viagem de Chihiro", "Avatar", "Vingadores", "Pantera Negra",
            "Doutor Estranho", "Guardiões da Galáxia", "Superman", "Mulher-Maravilha",
            "Coringa", "O Senhor dos Anéis", "O Hobbit", "As Crônicas de Nárnia",
            "Homem de Ferro", "Velozes e Furiosos", "Missão Impossível", "007 James Bond",
            "Exterminador do Futuro", "RoboCop", "Caça-Fantasmas", "Meninas Malvadas",
            "As Branquelas", "Se Beber Não Case", "Esqueceram de Mim", "O Máskara",
            "Forrest Gump", "Náufrago", "O Poderoso Chefão", "Clube da Luta",
            "Interestelar", "A Origem", "Gladiador", "Coração Valente",
            "Ratatouille", "Up Altas Aventuras", "WALL-E", "Viva A Vida é uma Festa"
        ],
        "Animais": [
            "Canguru", "Macaco", "Pinguim", "Elefante",
            "Cobra", "Sapo", "Flamingo", "Caranguejo",
            "Gorila", "Tubarão", "Galinha", "Gato",
            "Cachorro", "Coruja", "Jacaré", "Polvo",
            "Tartaruga", "Leão", "Girafa", "Morcego",
            "Bicho-preguiça", "Camaleão", "Avestruz", "Cavalo",
            "Abelha", "Borboleta", "Aranha", "Escorpião",
            "Formiga", "Louva-a-deus", "Golfinho", "Baleia",
            "Foca", "Leão-marinho", "Cavalo-marinho", "Água-viva",
            "Estrela-do-mar", "Lagosta", "Águia", "Papagaio",
            "Tucano", "Pavão", "Cisne", "Pato",
            "Urubu", "Beija-flor", "Urso", "Urso-polar",
            "Panda", "Lobo", "Raposa", "Tigre",
            "Onça-pintada", "Zebra", "Hipopótamo", "Rinoceronte",
            "Camelo", "Tamanduá", "Tatu", "Porco-espinho"
        ],
        "Comidas": [
            "Pizza", "Espaguete", "Sorvete", "Pipoca",
            "Hambúrguer", "Melancia", "Milho cozido", "Sushi",
            "Churrasco", "Banana", "Limão azedo", "Algodão-doce",
            "Taco", "Coco verde", "Sopa quente", "Picolé",
            "Panqueca", "Abacaxi", "Café quente", "Chiclete",
            "Cupcake", "Omelete", "Lagosta", "Fondue",
            "Pão francês", "Coxinha", "Pastel", "Pão de queijo",
            "Brigadeiro", "Beijinho", "Açaí", "Tapioca",
            "Feijoada", "Arroz com feijão", "Bife acebolado", "Batata frita",
            "Cachorro-quente", "Sanduíche", "Croissant", "Donut",
            "Bolo de aniversário", "Chocolate", "Marshmallow", "Pirulito",
            "Uva", "Morango", "Manga", "Laranja",
            "Abacate", "Kiwi", "Cebola", "Alho",
            "Pimenta", "Queijo", "Ovo frito", "Salada",
            "Lasanha", "Nhoque", "Ramen", "Yakissoba"
        ]
    ]
}
