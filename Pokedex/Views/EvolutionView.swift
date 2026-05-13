import SwiftUI

struct EvolutionView: View {
    let root: EvolutionNode

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Evolution chain").font(.headline)
            EvolutionChainRow(node: root)
        }
        .padding(.horizontal)
    }
}

private struct EvolutionChainRow: View {
    let node: EvolutionNode

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .center, spacing: 12) {
                EvolutionStage(node: node)

                if !node.children.isEmpty {
                    Image(systemName: "arrow.right")
                        .foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: 12) {
                    ForEach(node.children) { child in
                        VStack(alignment: .leading, spacing: 4) {
                            EvolutionStage(node: child)
                            let conditions = child.details
                                .map(\.summary)
                                .filter { !$0.isEmpty }
                                .joined(separator: ", ")
                            if !conditions.isEmpty {
                                Text(conditions)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }

            // Recurse into grandchildren via separate view (avoids
            // self-referential opaque return types).
            ForEach(node.children) { child in
                if !child.children.isEmpty {
                    EvolutionChainRow(node: child)
                }
            }
        }
    }
}

private struct EvolutionStage: View {
    let node: EvolutionNode

    var body: some View {
        NavigationLink(
            value: PokemonListItem(
                name: node.speciesName.lowercased(),
                url: "https://pokeapi.co/api/v2/pokemon/\(node.pokemonID)/"
            )
        ) {
            VStack {
                AsyncImage(url: node.spriteURL) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().scaledToFit()
                    default:
                        ProgressView()
                    }
                }
                .frame(width: 72, height: 72)

                Text(node.speciesName).font(.caption)
            }
        }
        .buttonStyle(.plain)
    }
}
