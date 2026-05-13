# SwiftUI Pokédex

A SwiftUI iOS app that consumes the public [PokéAPI](https://pokeapi.co) — list, search, and explore Pokémon with type matchups, abilities, base stats, and evolution chains.

## Requirements

- Xcode 16 or newer (project uses file-system synchronized groups, `objectVersion 77`)
- iOS 17.0+ simulator or device
- No third-party dependencies — pure SwiftUI + `URLSession`

## Getting started

```bash
open Pokedex.xcodeproj
```

Pick an iPhone simulator and press **Run** (`⌘R`).

## Project layout

```
Pokedex/
├── PokedexApp.swift          # @main entry point
├── RootTabView.swift         # Four-tab shell
├── Models/                   # Codable models for PokéAPI responses
├── Networking/
│   └── PokeAPIClient.swift   # actor-isolated async client + URLCache
├── ViewModels/               # @MainActor ObservableObjects
├── Views/                    # SwiftUI feature screens
└── Assets.xcassets/
SupportingFiles/
└── Info.plist
```

## Features

- **Pokédex tab** — paginated list (40/page) with official-artwork sprites
- **Search tab** — look up by name or National Dex number
- **Detail screen** — type badges, flavor text, base-stat bars, height/weight/XP, abilities, and a recursive evolution chain
- **Types tab** — grid of all 18 types → damage relations + Pokémon roster
- **Abilities tab** — paginated abilities → effect text + Pokémon roster

## Networking

`PokeAPIClient` is an `actor` wrapping a shared `URLSession` configured with:

- 20 MB memory + 100 MB disk `URLCache`
- `.returnCacheDataElseLoad` request policy
- `waitsForConnectivity = true`

Responses decode into strict `Codable` models with snake_case → camelCase mapping.
