import SwiftUI

struct SearchView: View {
    @State private var query: String = ""
    @State private var submittedQuery: String?

    var body: some View {
        Group {
            if let q = submittedQuery, !q.isEmpty {
                PokemonDetailView(idOrName: q)
            } else {
                ContentUnavailableView(
                    "Search PokéAPI",
                    systemImage: "magnifyingglass",
                    description: Text("Enter a Pokémon name (e.g. \"pikachu\") or National Dex number.")
                )
            }
        }
        .navigationTitle("Search")
        .searchable(text: $query, prompt: "Name or number")
        .onSubmit(of: .search) {
            submittedQuery = query
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .lowercased()
        }
    }
}
