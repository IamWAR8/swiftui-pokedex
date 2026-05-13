import SwiftUI

struct PokemonRowView: View {
    let item: PokemonListItem

    var body: some View {
        HStack(spacing: 16) {
            AsyncImage(url: item.spriteURL) { phase in
                switch phase {
                case .empty:
                    ProgressView()
                        .frame(width: 64, height: 64)
                case .success(let image):
                    image.resizable().scaledToFit()
                case .failure:
                    Image(systemName: "questionmark.circle")
                        .resizable().scaledToFit()
                        .foregroundStyle(.secondary)
                @unknown default:
                    EmptyView()
                }
            }
            .frame(width: 64, height: 64)

            VStack(alignment: .leading, spacing: 4) {
                Text(item.displayName)
                    .font(.headline)
                Text(String(format: "#%03d", item.id))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .padding(.vertical, 4)
    }
}
