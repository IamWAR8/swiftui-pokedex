import SwiftUI

struct PokemonDetailView: View {
    let idOrName: String
    @StateObject private var viewModel = PokemonDetailViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if viewModel.isLoading && viewModel.detail == nil {
                    ProgressView().frame(maxWidth: .infinity).padding(.top, 60)
                } else if let detail = viewModel.detail {
                    header(for: detail)
                    typesSection(for: detail)
                    if let flavor = viewModel.species?.englishFlavorText {
                        Text(flavor)
                            .font(.body)
                            .padding(.horizontal)
                    }
                    statsSection(for: detail)
                    physicalSection(for: detail)
                    abilitiesSection(for: detail)
                    if let root = viewModel.evolutionRoot {
                        EvolutionView(root: root)
                    }
                } else if let error = viewModel.errorMessage {
                    ContentUnavailableView(
                        "Could not load Pokémon",
                        systemImage: "exclamationmark.triangle",
                        description: Text(error)
                    )
                    .padding(.top, 60)
                }
            }
            .padding(.bottom, 24)
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationTitle(viewModel.detail?.displayName ?? idOrName.capitalized)
        .task { await viewModel.load(idOrName: idOrName) }
    }

    // MARK: - Sections

    @ViewBuilder
    private func header(for detail: PokemonDetail) -> some View {
        VStack(spacing: 8) {
            AsyncImage(url: detail.sprites.artworkURL) { phase in
                switch phase {
                case .empty: ProgressView().frame(height: 220)
                case .success(let image):
                    image.resizable().scaledToFit().frame(height: 220)
                case .failure:
                    Image(systemName: "photo")
                        .resizable().scaledToFit()
                        .frame(height: 220).foregroundStyle(.secondary)
                @unknown default: EmptyView()
                }
            }
            Text(String(format: "#%03d", detail.id))
                .font(.caption).foregroundStyle(.secondary)
            if let genus = viewModel.species?.englishGenus {
                Text(genus).font(.subheadline).foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 8)
    }

    @ViewBuilder
    private func typesSection(for detail: PokemonDetail) -> some View {
        HStack(spacing: 8) {
            ForEach(detail.types, id: \.slot) { slot in
                TypeBadge(name: slot.type.name)
            }
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private func statsSection(for detail: PokemonDetail) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Base stats").font(.headline)
            ForEach(detail.stats, id: \.stat.name) { stat in
                HStack {
                    Text(stat.stat.displayName)
                        .frame(width: 130, alignment: .leading)
                        .font(.subheadline)
                    ProgressView(value: Double(min(stat.baseStat, 200)), total: 200)
                        .tint(.accentColor)
                    Text("\(stat.baseStat)")
                        .font(.subheadline.monospacedDigit())
                        .frame(width: 40, alignment: .trailing)
                }
            }
        }
        .padding(.horizontal)
    }

    @ViewBuilder
    private func physicalSection(for detail: PokemonDetail) -> some View {
        HStack(spacing: 24) {
            VStack {
                Text("Height").font(.caption).foregroundStyle(.secondary)
                Text(String(format: "%.1f m", detail.heightMeters)).font(.title3.bold())
            }
            VStack {
                Text("Weight").font(.caption).foregroundStyle(.secondary)
                Text(String(format: "%.1f kg", detail.weightKilograms)).font(.title3.bold())
            }
            if let xp = detail.baseExperience {
                VStack {
                    Text("Base XP").font(.caption).foregroundStyle(.secondary)
                    Text("\(xp)").font(.title3.bold())
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal)
    }

    @ViewBuilder
    private func abilitiesSection(for detail: PokemonDetail) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Abilities").font(.headline)
            ForEach(detail.abilities, id: \.slot) { ability in
                NavigationLink(value: ability.ability.name) {
                    HStack {
                        Text(ability.ability.displayName)
                        if ability.isHidden {
                            Text("(Hidden)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundStyle(.tertiary)
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal)
        .navigationDestination(for: String.self) { abilityName in
            AbilityDetailView(name: abilityName)
        }
    }
}

struct TypeBadge: View {
    let name: String

    var body: some View {
        Text(name.capitalized)
            .font(.subheadline.weight(.semibold))
            .padding(.horizontal, 14)
            .padding(.vertical, 6)
            .background(TypePalette.color(for: name))
            .foregroundStyle(.white)
            .clipShape(Capsule())
    }
}
