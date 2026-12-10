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
            "Cavalo", "Sapo", "Cobra", "Girafa", "Polvo",
            "Capivara", "Tatu", "Tamanduá", "Arara", "Tucano",
            "Flamingo", "Pavão", "Galinha", "Pato", "Avestruz",
            "Canguru", "Coala", "Panda", "Morcego", "Bicho-preguiça",
            "Golfinho", "Baleia", "Caranguejo", "Água-viva", "Cavalo-marinho",
            "Abelha", "Formiga", "Caracol", "Camaleão", "Porco-espinho",
            "Ovelha", "Coelho", "Rinoceronte", "Zebra", "Lhama",
            "Vaca", "Porco", "Cabra", "Burro", "Peru",
            "Ganso", "Cisne", "Pomba", "Papagaio", "Águia",
            "Falcão", "Urubu", "Beija-flor", "Pelicano", "Tigre",
            "Onça", "Urso", "Lobo", "Raposa", "Veado",
            "Esquilo", "Rato", "Lontra", "Hipopótamo", "Camelo",
            "Búfalo", "Hiena", "Leopardo", "Gorila", "Foca",
            "Piranha", "Arraia", "Estrela-do-mar", "Lagosta", "Camarão",
            "Tartaruga", "Lagarto", "Lagartixa", "Salamandra", "Aranha",
            "Escorpião", "Joaninha", "Grilo", "Gafanhoto", "Barata",
            "Mosquito", "Mosca", "Minhoca", "Lagarta", "Besouro",
            "Furão", "Louva-a-deus", "Leão-marinho", "Cegonha", "Hamster",
            "Andorinha", "Mariposa", "Guaxinim"
        ],
        .professions: [
            "Bombeiro", "Astronauta", "Médico", "Cozinheiro", "Pirata",
            "Detetive", "Palhaço", "Professor", "Pintor", "Surfista",
            "Ninja", "Bailarina", "Dentista", "Fotógrafo", "Mágico",
            "Carteiro", "Piloto de Avião", "Maquinista", "Motorista de Ônibus", "Comissário de Bordo",
            "Cabeleireiro", "Barbeiro", "Costureira", "Sapateiro", "Relojoeiro",
            "Jardineiro", "Apicultor", "Veterinário", "Salva-vidas", "Guarda de Trânsito",
            "Pedreiro", "Eletricista", "Encanador", "Marceneiro", "Mecânico",
            "Confeiteiro", "Garçom", "Barista", "Feirante", "Repórter",
            "Maestro", "Dublador", "Arqueólogo", "Bibliotecário", "Árbitro de Futebol",
            "Padeiro", "Enfermeiro", "Farmacêutico", "Advogado", "Juiz",
            "Policial", "Segurança", "Porteiro", "Zelador", "Faxineiro",
            "Gari", "Motorista de Táxi", "Entregador", "Pescador", "Agricultor",
            "Vaqueiro", "Ator", "Cantor", "Pianista", "Baterista",
            "Desenhista", "Escritor", "Cientista", "Arquiteto", "Engenheiro",
            "Programador", "Secretária", "Recepcionista", "Vendedor", "Manicure",
            "Jornalista de Rádio", "Chaveiro", "Massagista", "Goleiro", "Pipoqueiro",
            "Tatuador", "Guia de Turismo"
        ],
        .foods: [
            "Bolo", "Pizza", "Hambúrguer", "Sorvete", "Pipoca",
            "Banana", "Melancia", "Macarrão", "Sushi", "Coxinha",
            "Pão de Queijo", "Chocolate", "Limão", "Ovo Frito", "Taco",
            "Brigadeiro", "Paçoca", "Pudim", "Churros", "Algodão-doce",
            "Maçã do Amor", "Cocada", "Picolé", "Goiabada", "Biscoito da Sorte",
            "Feijoada", "Tapioca", "Pastel", "Acarajé", "Cuscuz",
            "Pamonha", "Espiga de Milho", "Pão de Alho", "Batata Frita", "Cachorro-quente",
            "Lasanha", "Panqueca", "Sopa de Legumes", "Espetinho", "Omelete",
            "Abacaxi", "Jabuticaba", "Morango", "Maracujá", "Uva",
            "Arroz", "Feijão", "Farofa", "Purê de Batata", "Mandioca",
            "Polenta", "Almôndega", "Bife", "Frango Assado", "Costela",
            "Linguiça", "Bacon", "Ovo Cozido", "Camarão Empanado", "Queijo",
            "Presunto", "Azeitona", "Palmito", "Amendoim", "Castanha",
            "Cenoura", "Pepino", "Tomate", "Alface", "Abóbora",
            "Beterraba", "Brócolis", "Cogumelo", "Maçã", "Pera",
            "Laranja", "Manga", "Mamão", "Melão", "Kiwi",
            "Pêssego", "Cereja", "Coco", "Abacate", "Goiaba",
            "Açaí", "Gelatina", "Doce de Leite", "Mousse", "Brownie",
            "Geleia", "Mel", "Iogurte", "Biscoito", "Torrada",
            "Croissant", "Empada", "Quibe", "Esfiha", "Sanduíche",
            "Pão de Mel", "Canjica", "Salada de Frutas", "Rabanada", "Quindim",
            "Misto-quente", "Arroz-doce", "Biscoito de Polvilho"
        ],
        .characters: [
            "Homem-Aranha", "Batman", "Shrek", "Harry Potter", "Darth Vader",
            "Goku", "Pikachu", "Bob Esponja", "Elsa", "Mario",
            "Sonic", "Chaves", "Capitão América", "Coringa", "Woody",
            "Mônica", "Cebolinha", "Cascão", "Magali", "Chico Bento",
            "Menino Maluquinho", "Saci", "Cuca", "Emília", "Visconde de Sabugosa",
            "Snoopy", "Garfield", "Scooby-Doo", "Pernalonga", "Pica-Pau",
            "Pantera Cor-de-Rosa", "Mickey Mouse", "Pato Donald", "Pateta", "Stitch",
            "Moana", "Olaf", "Buzz Lightyear", "Nemo", "Wall-E",
            "Mulher-Maravilha", "Hulk", "Thor", "Yoda", "Wandinha",
            "Chapeuzinho Vermelho", "Lobo Mau", "Cinderela", "Branca de Neve", "Pinóquio",
            "Peter Pan", "Capitão Gancho", "Sininho", "Aladim", "Ariel",
            "Rapunzel", "Bela Adormecida", "Simba", "Timão", "Pumba",
            "Mufasa", "Mulan", "Pooh", "Dumbo", "Bambi",
            "Fiona", "Gato de Botas", "Superman", "Homem de Ferro", "Pantera Negra",
            "Flash", "Luigi", "Barbie", "Chapolin", "Dona Florinda",
            "Seu Madruga", "Naruto", "Popeye", "Olívia Palito", "Frankenstein",
            "Drácula", "Papai Noel", "Fada do Dente",
            "Peppa Pig", "Zorro", "Dona Benta", "Pequeno Príncipe", "Bob, o Construtor",
            "Ben 10"
        ],
        .actions: [
            "Andar de Bicicleta", "Escovar os Dentes", "Nadar", "Tocar Violão", "Pescar",
            "Fazer Pizza", "Tirar Foto", "Pular Corda", "Dirigir", "Surfar",
            "Jogar Basquete", "Cozinhar", "Dançar Ballet", "Pintar Quadro", "Andar a Cavalo",
            "Soltar Pipa", "Fazer Malabarismo", "Andar de Patins", "Subir uma Escada", "Remar",
            "Esquiar", "Fazer Embaixadinhas", "Lançar um Bumerangue", "Jogar Boliche", "Rebolar com Bambolê",
            "Abrir um Guarda-chuva", "Amarrar o Cadarço", "Encher um Balão", "Embrulhar um Presente", "Dobrar um Avião de Papel",
            "Trocar um Pneu", "Martelar um Prego", "Varrer o Chão", "Lavar Louça", "Estender Roupa",
            "Regar as Plantas", "Pentear o Cabelo", "Passar Fio Dental", "Ninar um Bebê", "Passear com o Cachorro",
            "Bater Palmas", "Tocar Bateria", "Reger uma Orquestra", "Soprar Velas", "Montar uma Barraca",
            "Bocejar", "Espirrar", "Soluçar", "Roncar", "Assobiar",
            "Gargalhar", "Chorar", "Piscar", "Fazer Careta", "Mandar um Beijo",
            "Dar Tchau", "Dar de Ombros", "Andar na Ponta dos Pés", "Engatinhar", "Rastejar",
            "Marchar", "Pular Amarelinha", "Virar Cambalhota", "Chutar uma Bola", "Bater um Pênalti",
            "Jogar Vôlei", "Saltar de Paraquedas", "Subir numa Árvore", "Patinar no Gelo", "Andar de Skate",
            "Fazer Flexão", "Levantar Peso", "Tocar Piano", "Tocar Flauta", "Cantar no Chuveiro",
            "Fazer um Bolo", "Quebrar um Ovo", "Descascar uma Banana", "Espremer uma Laranja", "Abrir um Pote",
            "Soprar a Sopa", "Fatiar Pão", "Picar Cebola", "Passar Roupa", "Dobrar uma Camiseta",
            "Arrumar a Cama", "Trocar uma Lâmpada", "Aspirar o Tapete", "Limpar uma Janela", "Costurar um Botão",
            "Passar Batom", "Fazer a Barba", "Cortar as Unhas", "Calçar uma Bota", "Colocar uma Mochila",
            "Fazer as Malas", "Empurrar um Carrinho", "Tocar a Campainha", "Digitar no Teclado", "Carregar uma Caixa",
            "Ler um Jornal", "Montar um Quebra-cabeça", "Fazer Bolhas de Sabão", "Construir um Castelo de Areia", "Acender uma Lanterna",
            "Enxugar o Cabelo", "Fazer um Gol", "Trocar uma Fralda", "Abrir uma Garrafa", "Peneirar Farinha",
            "Serrar Madeira", "Tocar Sino", "Fazer um Laço", "Colar um Adesivo", "Pendurar um Quadro"
        ],
        .places: [
            "Praia", "Hospital", "Escola", "Cinema", "Aeroporto",
            "Restaurante", "Biblioteca", "Academia", "Zoológico", "Shopping",
            "Parque de Diversões", "Museu", "Supermercado", "Estádio", "Padaria",
            "Circo", "Aquário", "Planetário", "Teatro", "Quadra de Tênis",
            "Pista de Patinação", "Piscina", "Boliche", "Parque Aquático", "Acampamento",
            "Fazenda", "Pomar", "Floresta", "Deserto", "Caverna",
            "Cachoeira", "Ilha", "Vulcão", "Farol", "Porto",
            "Estação de Trem", "Rodoviária", "Posto de Gasolina", "Oficina Mecânica", "Salão de Beleza",
            "Feira Livre", "Floricultura", "Castelo", "Estúdio de Gravação", "Estação Espacial",
            "Praça", "Parquinho", "Jardim", "Horta", "Quintal",
            "Varanda", "Garagem", "Cozinha", "Banheiro", "Quarto",
            "Sala de Aula", "Refeitório", "Laboratório", "Consultório", "Farmácia",
            "Banco", "Correios", "Delegacia", "Quartel de Bombeiros", "Prefeitura",
            "Igreja", "Cemitério", "Hotel", "Pousada", "Sorveteria",
            "Pizzaria", "Cafeteria", "Açougue", "Peixaria", "Banca de Jornal",
            "Loja de Brinquedos", "Pet Shop", "Lavanderia", "Estacionamento", "Ponto de Ônibus",
            "Estação de Metrô", "Ponte", "Túnel", "Estrada", "Montanha",
            "Lago", "Rio", "Pântano", "Oásis", "Polo Norte",
            "Lanchonete", "Papelaria", "Campo de Futebol", "Mirante", "Praça de Alimentação",
            "Portão de Embarque", "Sala de Espera"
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
    
    /// Chooses an unused word when possible, reusing the full pool when all candidates have been drawn.
    public static func randomWord(
        for theme: WordTheme,
        excluding usedWords: Set<String> = []
    ) -> String {
        let all = words(for: theme)
        let available = all.filter { !usedWords.contains($0) }
        return (available.isEmpty ? all : available).randomElement() ?? "Bolo"
    }
}
