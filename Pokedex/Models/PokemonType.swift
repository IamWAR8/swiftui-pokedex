import Foundation
import SwiftUI

struct PokemonTypeListResponse: Decodable {
    let results: [NamedAPIResource]
}

struct PokemonTypeDetail: Decodable, Hashable {
    let id: Int
    let name: String
    let pokemon: [TypePokemonEntry]
    let damageRelations: DamageRelations

    enum CodingKeys: String, CodingKey {
        case id, name, pokemon
        case damageRelations = "damage_relations"
    }
}

struct TypePokemonEntry: Decodable, Hashable {
    let pokemon: NamedAPIResource
    let slot: Int
}

struct DamageRelations: Decodable, Hashable {
    let doubleDamageFrom: [NamedAPIResource]
    let doubleDamageTo: [NamedAPIResource]
    let halfDamageFrom: [NamedAPIResource]
    let halfDamageTo: [NamedAPIResource]
    let noDamageFrom: [NamedAPIResource]
    let noDamageTo: [NamedAPIResource]

    enum CodingKeys: String, CodingKey {
        case doubleDamageFrom = "double_damage_from"
        case doubleDamageTo   = "double_damage_to"
        case halfDamageFrom   = "half_damage_from"
        case halfDamageTo     = "half_damage_to"
        case noDamageFrom     = "no_damage_from"
        case noDamageTo       = "no_damage_to"
    }
}

/// Map a Pokémon type name to a representative colour for UI.
enum TypePalette {
    static func color(for type: String) -> Color {
        switch type.lowercased() {
        case "normal":   return Color(red: 0.66, green: 0.66, blue: 0.47)
        case "fire":     return Color(red: 0.94, green: 0.50, blue: 0.19)
        case "water":    return Color(red: 0.40, green: 0.56, blue: 0.94)
        case "electric": return Color(red: 0.97, green: 0.81, blue: 0.19)
        case "grass":    return Color(red: 0.48, green: 0.78, blue: 0.30)
        case "ice":      return Color(red: 0.60, green: 0.85, blue: 0.85)
        case "fighting": return Color(red: 0.76, green: 0.18, blue: 0.16)
        case "poison":   return Color(red: 0.64, green: 0.24, blue: 0.63)
        case "ground":   return Color(red: 0.88, green: 0.75, blue: 0.42)
        case "flying":   return Color(red: 0.66, green: 0.56, blue: 0.94)
        case "psychic":  return Color(red: 0.98, green: 0.33, blue: 0.53)
        case "bug":      return Color(red: 0.65, green: 0.72, blue: 0.10)
        case "rock":     return Color(red: 0.71, green: 0.62, blue: 0.22)
        case "ghost":    return Color(red: 0.44, green: 0.34, blue: 0.59)
        case "dragon":   return Color(red: 0.44, green: 0.21, blue: 0.99)
        case "dark":     return Color(red: 0.44, green: 0.34, blue: 0.27)
        case "steel":    return Color(red: 0.72, green: 0.72, blue: 0.81)
        case "fairy":    return Color(red: 0.93, green: 0.60, blue: 0.67)
        default:         return .gray
        }
    }
}
