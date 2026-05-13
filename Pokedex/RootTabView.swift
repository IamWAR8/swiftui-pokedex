import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            NavigationStack {
                PokemonListView()
            }
            .tabItem { Label("Pokédex", systemImage: "list.bullet.rectangle") }

            NavigationStack {
                SearchView()
            }
            .tabItem { Label("Search", systemImage: "magnifyingglass") }

            NavigationStack {
                TypesView()
            }
            .tabItem { Label("Types", systemImage: "flame") }

            NavigationStack {
                AbilitiesView()
            }
            .tabItem { Label("Abilities", systemImage: "sparkles") }
        }
    }
}

#Preview {
    RootTabView()
}
