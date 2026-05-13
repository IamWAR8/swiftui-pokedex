import Foundation

// MARK: - List endpoint

struct PokemonListResponse: Decodable {
    let count: Int
    let next: String?
    let previous: String?
    let results: [PokemonListItem]
}

struct PokemonListItem: Decodable, Identifiable, Hashable {
    let name: String
    let url: String

    /// Derive id from the URL: https://pokeapi.co/api/v2/pokemon/25/
    var id: Int {
        let trimmed = url.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        return Int(trimmed.split(separator: "/").last ?? "0") ?? 0
    }

    var displayName: String { name.capitalized }

    var spriteURL: URL? {
        URL(string: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/\(id).png")
    }
}
