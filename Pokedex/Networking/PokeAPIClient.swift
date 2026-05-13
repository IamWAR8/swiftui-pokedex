import Foundation

/// Minimal async client for https://pokeapi.co
///
/// PokéAPI is a public, unauthenticated REST API. We cache responses with
/// URLCache to avoid hammering the service during scrolling and re-entry.
actor PokeAPIClient {
    static let shared = PokeAPIClient()

    private let baseURL = URL(string: "https://pokeapi.co/api/v2")!
    private let session: URLSession
    private let decoder: JSONDecoder

    init() {
        let config = URLSessionConfiguration.default
        config.urlCache = URLCache(
            memoryCapacity: 20 * 1024 * 1024,
            diskCapacity: 100 * 1024 * 1024,
            diskPath: "pokeapi-cache"
        )
        config.requestCachePolicy = .returnCacheDataElseLoad
        config.waitsForConnectivity = true
        self.session = URLSession(configuration: config)
        self.decoder = JSONDecoder()
    }

    // MARK: - List

    /// Fetch a page of Pokémon. PokéAPI uses offset/limit pagination.
    func fetchPokemonList(offset: Int = 0, limit: Int = 40) async throws -> PokemonListResponse {
        let url = baseURL
            .appendingPathComponent("pokemon")
            .appending(queryItems: [
                URLQueryItem(name: "offset", value: String(offset)),
                URLQueryItem(name: "limit", value: String(limit)),
            ])
        return try await get(url)
    }

    // MARK: - Detail

    func fetchPokemonDetail(idOrName: String) async throws -> PokemonDetail {
        let url = baseURL
            .appendingPathComponent("pokemon")
            .appendingPathComponent(idOrName.lowercased())
        return try await get(url)
    }

    func fetchSpecies(idOrName: String) async throws -> PokemonSpecies {
        let url = baseURL
            .appendingPathComponent("pokemon-species")
            .appendingPathComponent(idOrName.lowercased())
        return try await get(url)
    }

    func fetchEvolutionChain(url: URL) async throws -> EvolutionChainResponse {
        try await get(url)
    }

    // MARK: - Types

    func fetchTypeList() async throws -> PokemonTypeListResponse {
        let url = baseURL
            .appendingPathComponent("type")
            .appending(queryItems: [URLQueryItem(name: "limit", value: "30")])
        return try await get(url)
    }

    func fetchTypeDetail(name: String) async throws -> PokemonTypeDetail {
        let url = baseURL
            .appendingPathComponent("type")
            .appendingPathComponent(name.lowercased())
        return try await get(url)
    }

    // MARK: - Abilities

    func fetchAbilityList(offset: Int = 0, limit: Int = 50) async throws -> AbilityListResponse {
        let url = baseURL
            .appendingPathComponent("ability")
            .appending(queryItems: [
                URLQueryItem(name: "offset", value: String(offset)),
                URLQueryItem(name: "limit", value: String(limit)),
            ])
        return try await get(url)
    }

    func fetchAbilityDetail(idOrName: String) async throws -> AbilityDetail {
        let url = baseURL
            .appendingPathComponent("ability")
            .appendingPathComponent(idOrName.lowercased())
        return try await get(url)
    }

    // MARK: - Core

    private func get<T: Decodable>(_ url: URL) async throws -> T {
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        guard (200...299).contains(http.statusCode) else {
            throw APIError.httpStatus(http.statusCode)
        }
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw APIError.decoding(error)
        }
    }
}

enum APIError: LocalizedError {
    case invalidResponse
    case httpStatus(Int)
    case decoding(Error)

    var errorDescription: String? {
        switch self {
        case .invalidResponse:           return "The server returned an unexpected response."
        case .httpStatus(let code):      return "Request failed with HTTP \(code)."
        case .decoding(let underlying):  return "Could not decode response: \(underlying.localizedDescription)"
        }
    }
}

// MARK: - Helpers

private extension URL {
    func appending(queryItems: [URLQueryItem]) -> URL {
        guard var comps = URLComponents(url: self, resolvingAgainstBaseURL: false) else { return self }
        comps.queryItems = (comps.queryItems ?? []) + queryItems
        return comps.url ?? self
    }
}
