//
//  CharacterDetailsFeature.swift
//  RickAndMorty
//
//  Created by Kacper Kościółek on 6/10/26.
//

import SwiftUI
import ComposableArchitecture

@Reducer
struct CharacterDetailsFeature {

    @Dependency(\.favoritesStorage) var favoritesStorage
    
    @ObservableState
    struct State: Equatable {
        let character: Character
        var isFavorite: Bool = false
    }

    enum Action {
        case loadFavoriteStatus
        case toggleFavoriteStatus
    }

    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case .loadFavoriteStatus:
                let favorites = favoritesStorage.load()
                let isFavorite = favorites.contains(state.character.id)
                state.isFavorite = isFavorite
                return .none
            case .toggleFavoriteStatus:
                var favorites = favoritesStorage.load()

                if favorites.contains(state.character.id) {
                    favorites.remove(state.character.id)
                    state.isFavorite = false
                } else {
                    favorites.insert(state.character.id)
                    state.isFavorite = true
                }
                FavoritesStorage.save(favorites)
                return .none
            }
        }
    }
}
