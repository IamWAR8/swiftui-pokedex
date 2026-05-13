import SwiftUI

struct PokemonListView: View {
    @StateObject private var viewModel = PokemonListViewModel()

    var body: some View {
        List {
            ForEach(viewModel.items) { item in
                NavigationLink(value: item) {
                    PokemonRowView(item: item)
                }
            }

            if viewModel.canLoadMore {
                HStack {
                    Spacer()
                    ProgressView()
                    Spacer()
                }
                .task { await viewModel.loadMore() }
            }
        }
        .listStyle(.plain)
        .navigationTitle("Pokédex")
        .navigationDestination(for: PokemonListItem.self) { item in
            PokemonDetailView(idOrName: item.name)
        }
        .task { await viewModel.loadInitialIfNeeded() }
        .overlay {
            if let error = viewModel.errorMessage, viewModel.items.isEmpty {
                ContentUnavailableView(
                    "Could not load Pokédex",
                    systemImage: "wifi.exclamationmark",
                    description: Text(error)
                )
            }
        }
    }
}
