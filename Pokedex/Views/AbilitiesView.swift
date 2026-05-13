import SwiftUI

@MainActor
final class AbilitiesViewModel: ObservableObject {
    @Published private(set) var abilities: [NamedAPIResource] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var canLoadMore = true

    private var offset = 0
    private let pageSize = 50

    func loadInitialIfNeeded() async {
        guard abilities.isEmpty else { return }
        await loadMore()
    }

    func loadMore() async {
        guard !isLoading, canLoadMore else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            let response = try await PokeAPIClient.shared.fetchAbilityList(offset: offset, limit: pageSize)
            abilities.append(contentsOf: response.results)
            offset += pageSize
            canLoadMore = response.next != nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

struct AbilitiesView: View {
    @StateObject private var viewModel = AbilitiesViewModel()

    var body: some View {
        List {
            ForEach(viewModel.abilities, id: \.name) { ability in
                NavigationLink(value: ability.name) {
                    Text(ability.displayName)
                }
            }
            if viewModel.canLoadMore {
                HStack { Spacer(); ProgressView(); Spacer() }
                    .task { await viewModel.loadMore() }
            }
        }
        .navigationTitle("Abilities")
        .navigationDestination(for: String.self) { name in
            AbilityDetailView(name: name)
        }
        .task { await viewModel.loadInitialIfNeeded() }
    }
}

@MainActor
final class AbilityDetailViewModel: ObservableObject {
    @Published private(set) var detail: AbilityDetail?
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?

    func load(name: String) async {
        isLoading = true
        defer { isLoading = false }
        do {
            detail = try await PokeAPIClient.shared.fetchAbilityDetail(idOrName: name)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

struct AbilityDetailView: View {
    let name: String
    @StateObject private var viewModel = AbilityDetailViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let detail = viewModel.detail {
                    if let shortEffect = detail.englishShortEffect {
                        Text(shortEffect)
                            .font(.headline)
                            .padding(.horizontal)
                    }
                    if let effect = detail.englishEffect, effect != detail.englishShortEffect {
                        Text(effect)
                            .padding(.horizontal)
                    }

                    Divider().padding(.horizontal)

                    Text("Pokémon with this ability")
                        .font(.headline)
                        .padding(.horizontal)

                    VStack(spacing: 0) {
                        ForEach(detail.pokemon.prefix(50), id: \.pokemon.name) { entry in
                            NavigationLink(value: entry.pokemon.name) {
                                HStack {
                                    Text(entry.pokemon.displayName)
                                    if entry.isHidden {
                                        Text("(Hidden)")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundStyle(.tertiary)
                                }
                                .padding(.vertical, 10)
                                .padding(.horizontal)
                            }
                            .buttonStyle(.plain)
                            Divider().padding(.leading)
                        }
                    }
                } else if viewModel.isLoading {
                    ProgressView().padding(.top, 60)
                } else if let error = viewModel.errorMessage {
                    Text(error).foregroundStyle(.red).padding()
                }
            }
            .padding(.vertical)
        }
        .navigationTitle(name.replacingOccurrences(of: "-", with: " ").capitalized)
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(for: String.self) { pokemonName in
            PokemonDetailView(idOrName: pokemonName)
        }
        .task { await viewModel.load(name: name) }
    }
}
