import Foundation

struct EvolutionChainResponse: Decodable, Hashable {
    let id: Int
    let chain: ChainLink
}

struct ChainLink: Decodable, Hashable {
    let species: NamedAPIResource
    let evolvesTo: [ChainLink]
    let evolutionDetails: [EvolutionDetail]

    enum CodingKeys: String, CodingKey {
        case species
        case evolvesTo = "evolves_to"
        case evolutionDetails = "evolution_details"
    }
}

struct EvolutionDetail: Decodable, Hashable {
    let minLevel: Int?
    let trigger: NamedAPIResource?
    let item: NamedAPIResource?

    enum CodingKeys: String, CodingKey {
        case trigger, item
        case minLevel = "min_level"
    }

    var summary: String {
        var parts: [String] = []
        if let lvl = minLevel { parts.append("Lv. \(lvl)") }
        if let item = item { parts.append("Use \(item.displayName)") }
        if let trigger = trigger, parts.isEmpty {
            parts.append(trigger.displayName)
        }
        return parts.joined(separator: " · ")
    }
}

/// Flattened representation used by the evolution view.
struct EvolutionNode: Identifiable, Hashable {
    let id = UUID()
    let speciesName: String
    let pokemonID: Int
    let details: [EvolutionDetail]
    let children: [EvolutionNode]

    var spriteURL: URL? {
        URL(string: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/\(pokemonID).png")
    }
}

extension ChainLink {
    func toNode() -> EvolutionNode {
        EvolutionNode(
            speciesName: species.displayName,
            pokemonID: Self.id(from: species.url),
            details: evolutionDetails,
            children: evolvesTo.map { $0.toNode() }
        )
    }

    private static func id(from url: String) -> Int {
        let trimmed = url.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        return Int(trimmed.split(separator: "/").last ?? "0") ?? 0
    }
}
