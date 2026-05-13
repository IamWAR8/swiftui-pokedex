import Foundation

struct PokemonSpecies: Decodable, Hashable {
    let id: Int
    let name: String
    let flavorTextEntries: [FlavorTextEntry]
    let evolutionChain: APIResourceURL
    let genera: [Genus]

    enum CodingKeys: String, CodingKey {
        case id, name, genera
        case flavorTextEntries = "flavor_text_entries"
        case evolutionChain = "evolution_chain"
    }

    var englishFlavorText: String? {
        flavorTextEntries
            .first(where: { $0.language.name == "en" })?
            .flavorText
            .replacingOccurrences(of: "\n", with: " ")
            .replacingOccurrences(of: "\u{000C}", with: " ")
    }

    var englishGenus: String? {
        genera.first(where: { $0.language.name == "en" })?.genus
    }
}

struct FlavorTextEntry: Decodable, Hashable {
    let flavorText: String
    let language: NamedAPIResource

    enum CodingKeys: String, CodingKey {
        case language
        case flavorText = "flavor_text"
    }
}

struct Genus: Decodable, Hashable {
    let genus: String
    let language: NamedAPIResource
}

struct APIResourceURL: Decodable, Hashable {
    let url: String
}
