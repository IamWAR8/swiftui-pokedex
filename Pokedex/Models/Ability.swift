import Foundation

struct AbilityListResponse: Decodable {
    let count: Int
    let next: String?
    let previous: String?
    let results: [NamedAPIResource]
}

struct AbilityDetail: Decodable, Hashable {
    let id: Int
    let name: String
    let effectEntries: [AbilityEffectEntry]
    let flavorTextEntries: [AbilityFlavorTextEntry]
    let pokemon: [AbilityPokemonEntry]

    enum CodingKeys: String, CodingKey {
        case id, name, pokemon
        case effectEntries = "effect_entries"
        case flavorTextEntries = "flavor_text_entries"
    }

    var englishEffect: String? {
        effectEntries.first(where: { $0.language.name == "en" })?.effect
    }

    var englishShortEffect: String? {
        effectEntries.first(where: { $0.language.name == "en" })?.shortEffect
    }
}

struct AbilityEffectEntry: Decodable, Hashable {
    let effect: String
    let shortEffect: String
    let language: NamedAPIResource

    enum CodingKeys: String, CodingKey {
        case effect, language
        case shortEffect = "short_effect"
    }
}

struct AbilityFlavorTextEntry: Decodable, Hashable {
    let flavorText: String
    let language: NamedAPIResource

    enum CodingKeys: String, CodingKey {
        case language
        case flavorText = "flavor_text"
    }
}

struct AbilityPokemonEntry: Decodable, Hashable {
    let isHidden: Bool
    let pokemon: NamedAPIResource

    enum CodingKeys: String, CodingKey {
        case pokemon
        case isHidden = "is_hidden"
    }
}
