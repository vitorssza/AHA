//
//  WordTheme.swift
//  AHA
//
//  Created by Juan Gabriel Borsacchi Marques on 07/12/26.
//


import Foundation

public enum WordTheme: String, CaseIterable, Codable, Identifiable, Sendable {
    case animals = "Animais"
    case professions = "Profissões"
    case foods = "Comidas"
    case general = "Geral"

    public var id: String { rawValue }
}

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
        ]
    ]
    
    public static func randomEntry(
        for theme: WordTheme,
        excluding usedWords: Set<String> = []
    ) -> (word: String, actualTheme: WordTheme) {
        let sourceThemes: [WordTheme] = theme == .general
            ? [.animals, .professions, .foods]
            : [theme]
        let chosenTheme = sourceThemes.randomElement() ?? .foods
        let word = randomWord(for: chosenTheme, excluding: usedWords)
        return (word, chosenTheme)
    }

    public static func words(for theme: WordTheme) -> [String] {
        if theme == .general {
            return wordsByTheme.values.flatMap { $0 }
        }
        return wordsByTheme[theme] ?? []
    }

    public static func randomWord(
        for theme: WordTheme,
        excluding usedWords: Set<String> = []
    ) -> String {
        let all = words(for: theme)
        let available = all.filter { !usedWords.contains($0) }
        return (available.isEmpty ? all : available).randomElement() ?? "Bolo"
    }
}
