import Foundation

@MainActor
final class PokemonDetailViewModel: ObservableObject {
    @Published private(set) var detail: PokemonDetail?
    @Published private(set) var species: PokemonSpecies?
    @Published private(set) var evolutionRoot: EvolutionNode?
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?

    private let client = PokeAPIClient.shared

    func load(idOrName: String) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let detail = try await client.fetchPokemonDetail(idOrName: idOrName)
            self.detail = detail

            let species = try await client.fetchSpecies(idOrName: detail.species.name)
            self.species = species

            if let url = URL(string: species.evolutionChain.url) {
                let chain = try await client.fetchEvolutionChain(url: url)
                self.evolutionRoot = chain.chain.toNode()
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
