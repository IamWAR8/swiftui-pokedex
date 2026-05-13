import Foundation

@MainActor
final class PokemonListViewModel: ObservableObject {
    @Published private(set) var items: [PokemonListItem] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var canLoadMore = true

    private let pageSize = 40
    private var offset = 0
    private let client = PokeAPIClient.shared

    func loadInitialIfNeeded() async {
        guard items.isEmpty else { return }
        await loadMore()
    }

    func loadMore() async {
        guard !isLoading, canLoadMore else { return }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let response = try await client.fetchPokemonList(offset: offset, limit: pageSize)
            // Filter out alternate forms / placeholders (id == 0)
            let valid = response.results.filter { $0.id > 0 && $0.id < 10000 }
            items.append(contentsOf: valid)
            offset += pageSize
            canLoadMore = response.next != nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
