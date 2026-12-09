//
//  WordTheme.swift
//  AHA
//
//  Created by Juan Gabriel Borsacchi Marques on 07/12/26.
//


import Foundation

/// A selectable category of prompts.
///
/// The general category draws from the six concrete themes.
public enum WordTheme: String, CaseIterable, Codable, Identifiable, Sendable {
    case animals = "Animais"
    case professions = "Profissões"
    case foods = "Comidas"
    case characters = "Personagens"
    case actions = "Ações"
    case places = "Lugares"
    case general = "Geral"

    public var id: String { rawValue }
}

/// The Portuguese prompt pools shared by the games.
///
/// Callers supply their previously used words to reduce repeats across rounds.
public enum WordCatalog {
    private static let wordsByTheme: [WordTheme: [String]] = [
        .animals: [
            "Cachorro", "Gato", "Elefante", "Leão", "Macaco",
            "Pinguim", "Tubarão", "Borboleta", "Jacaré", "Coruja",
            "Cavalo", "Sapo", "Cobra", "Girafa", "Polvo"
        ],
        .professions: [
            "Bombeiro", "Astronauta", "Médico", "Cozinheiro", "Pirata",
            "Detetive", "Palhaço", "Professor", "Pintor", "Surfista",
            "Ninja", "Bailarina", "Dentista", "Fotógrafo", "Mágico"
        ],
        .foods: [
            "Bolo", "Pizza", "Hambúrguer", "Sorvete", "Pipoca",
            "Banana", "Melancia", "Macarrão", "Sushi", "Coxinha",
            "Pão de Queijo", "Chocolate", "Limão", "Ovo Frito", "Taco"
        ],
        .characters: [
            "Homem-Aranha", "Batman", "Shrek", "Harry Potter", "Darth Vader",
            "Goku", "Pikachu", "Bob Esponja", "Elsa", "Mario",
            "Sonic", "Chaves", "Capitão América", "Coringa", "Woody"
        ],
        .actions: [
            "Andar de Bicicleta", "Escovar os Dentes", "Nadar", "Tocar Violão", "Pescar",
            "Fazer Pizza", "Tirar Foto", "Pular Corda", "Dirigir", "Surfar",
            "Jogar Basquete", "Cozinhar", "Dançar Ballet", "Pintar Quadro", "Andar a Cavalo"
        ],
        .places: [
            "Praia", "Hospital", "Escola", "Cinema", "Aeroporto",
            "Restaurante", "Biblioteca", "Academia", "Zoológico", "Shopping",
            "Parque de Diversões", "Museu", "Supermercado", "Estádio", "Padaria"
        ]
    ]
    
    /// Draws a word and returns its concrete theme.
    ///
    /// A general-theme draw selects the category before selecting a word within it.
    public static func randomEntry(
        for theme: WordTheme,
        excluding usedWords: Set<String> = []
    ) -> (word: String, actualTheme: WordTheme) {
        let sourceThemes: [WordTheme] = theme == .general
            ? WordTheme.allCases.filter { $0 != .general }
            : [theme]
        let chosenTheme = sourceThemes.randomElement() ?? .foods
        let word = randomWord(for: chosenTheme, excluding: usedWords)
        return (word, chosenTheme)
    }

    /// Returns the category’s word pool, combining every concrete category for the general theme.
    public static func words(for theme: WordTheme) -> [String] {
        if theme == .general {
            return wordsByTheme.values.flatMap { $0 }
        }
        return wordsByTheme[theme] ?? []
    }

    /// Chooses an unused word when possible, reusing the full pool when all candidates have been
    /// drawn.
    public static func randomWord(
        for theme: WordTheme,
        excluding usedWords: Set<String> = []
    ) -> String {
        let all = words(for: theme)
        let available = all.filter { !usedWords.contains($0) }
        return (available.isEmpty ? all : available).randomElement() ?? "Bolo"
    }
}
