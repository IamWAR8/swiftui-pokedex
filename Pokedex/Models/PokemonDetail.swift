import Foundation

// MARK: - Pokémon detail

struct PokemonDetail: Decodable, Identifiable, Hashable {
    let id: Int
    let name: String
    let height: Int          // decimetres
    let weight: Int          // hectograms
    let baseExperience: Int?
    let types: [TypeSlot]
    let abilities: [AbilitySlot]
    let stats: [StatSlot]
    let sprites: Sprites
    let species: NamedAPIResource

    var displayName: String { name.capitalized }

    /// Height in metres
    var heightMeters: Double { Double(height) / 10.0 }

    /// Weight in kilograms
    var weightKilograms: Double { Double(weight) / 10.0 }

    enum CodingKeys: String, CodingKey {
        case id, name, height, weight, types, abilities, stats, sprites, species
        case baseExperience = "base_experience"
    }
}

struct TypeSlot: Decodable, Hashable {
    let slot: Int
    let type: NamedAPIResource
}

struct AbilitySlot: Decodable, Hashable {
    let slot: Int
    let isHidden: Bool
    let ability: NamedAPIResource

    enum CodingKeys: String, CodingKey {
        case slot, ability
        case isHidden = "is_hidden"
    }
}

struct StatSlot: Decodable, Hashable {
    let baseStat: Int
    let effort: Int
    let stat: NamedAPIResource

    enum CodingKeys: String, CodingKey {
        case effort, stat
        case baseStat = "base_stat"
    }
}

struct Sprites: Decodable, Hashable {
    let frontDefault: String?
    let other: OtherSprites?

    enum CodingKeys: String, CodingKey {
        case other
        case frontDefault = "front_default"
    }

    var artworkURL: URL? {
        if let s = other?.officialArtwork?.frontDefault { return URL(string: s) }
        if let s = frontDefault { return URL(string: s) }
        return nil
    }
}

struct OtherSprites: Decodable, Hashable {
    let officialArtwork: OfficialArtwork?

    enum CodingKeys: String, CodingKey {
        case officialArtwork = "official-artwork"
    }
}

struct OfficialArtwork: Decodable, Hashable {
    let frontDefault: String?

    enum CodingKeys: String, CodingKey {
        case frontDefault = "front_default"
    }
}

struct NamedAPIResource: Decodable, Hashable {
    let name: String
    let url: String

    var displayName: String { name.replacingOccurrences(of: "-", with: " ").capitalized }
}
