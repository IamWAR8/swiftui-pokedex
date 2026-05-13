import SwiftUI

@MainActor
final class TypesViewModel: ObservableObject {
    @Published private(set) var types: [NamedAPIResource] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?

    func load() async {
        guard types.isEmpty else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            let response = try await PokeAPIClient.shared.fetchTypeList()
            // Filter "unknown" / "shadow" pseudo-types
            self.types = response.results.filter {
                !["unknown", "shadow", "stellar"].contains($0.name)
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

struct TypesView: View {
    @StateObject private var viewModel = TypesViewModel()

    private let columns = [
        GridItem(.adaptive(minimum: 110), spacing: 12)
    ]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(viewModel.types, id: \.name) { type in
                    NavigationLink(value: type.name) {
                        VStack {
                            Image(systemName: "circle.hexagongrid.fill")
                                .font(.title)
                                .foregroundStyle(.white)
                            Text(type.displayName)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.white)
                        }
                        .frame(maxWidth: .infinity, minHeight: 90)
                        .background(TypePalette.color(for: type.name))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Types")
        .navigationDestination(for: String.self) { name in
            TypeDetailView(name: name)
        }
        .task { await viewModel.load() }
        .overlay {
            if viewModel.isLoading && viewModel.types.isEmpty {
                ProgressView()
            }
        }
    }
}

@MainActor
final class TypeDetailViewModel: ObservableObject {
    @Published private(set) var detail: PokemonTypeDetail?
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?

    func load(name: String) async {
        isLoading = true
        defer { isLoading = false }
        do {
            detail = try await PokeAPIClient.shared.fetchTypeDetail(name: name)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

struct TypeDetailView: View {
    let name: String
    @StateObject private var viewModel = TypeDetailViewModel()

    var body: some View {
        List {
            if let detail = viewModel.detail {
                Section("Strong against") {
                    typeBadges(detail.damageRelations.doubleDamageTo)
                }
                Section("Weak against") {
                    typeBadges(detail.damageRelations.doubleDamageFrom)
                }
                Section("Resists") {
                    typeBadges(detail.damageRelations.halfDamageFrom)
                }
                Section("Immune to (when attacked)") {
                    typeBadges(detail.damageRelations.noDamageFrom)
                }
                Section("Pokémon") {
                    ForEach(detail.pokemon.prefix(50), id: \.pokemon.name) { entry in
                        NavigationLink(value: entry.pokemon.name) {
                            Text(entry.pokemon.displayName)
                        }
                    }
                }
            } else if viewModel.isLoading {
                ProgressView()
            } else if let error = viewModel.errorMessage {
                Text(error).foregroundStyle(.red)
            }
        }
        .navigationTitle(name.capitalized)
        .navigationDestination(for: String.self) { pokemonName in
            PokemonDetailView(idOrName: pokemonName)
        }
        .task { await viewModel.load(name: name) }
    }

    @ViewBuilder
    private func typeBadges(_ types: [NamedAPIResource]) -> some View {
        if types.isEmpty {
            Text("—").foregroundStyle(.secondary)
        } else {
            FlowLayout(spacing: 6) {
                ForEach(types, id: \.name) { t in
                    TypeBadge(name: t.name)
                }
            }
            .padding(.vertical, 4)
        }
    }
}

/// Simple wrap-around layout for badges.
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var x: CGFloat = 0, y: CGFloat = 0, rowHeight: CGFloat = 0, totalHeight: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth {
                x = 0
                y += rowHeight + spacing
                totalHeight = y
                rowHeight = 0
            }
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        totalHeight = y + rowHeight
        return CGSize(width: maxWidth.isFinite ? maxWidth : x, height: totalHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > bounds.maxX {
                x = bounds.minX
                y += rowHeight + spacing
                rowHeight = 0
            }
            subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}
