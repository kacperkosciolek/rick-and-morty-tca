//
//  CharactersListFeature.swift
//  RickAndMorty
//
//  Created by Kacper Kościółek on 6/9/26.
//

import SwiftUI
import ComposableArchitecture

@Reducer
struct CharactersListFeature {
    @Dependency(\.apiClient) var apiClient
    @Dependency(\.favoritesStorage) var favoritesStorage
    
    @ObservableState
    struct State: Equatable {
        var allCharacters: [Character] = []
        var nextPageURL: String?
        
        var favoriteCharacters: [Character] = []
        
        var selectedFilter: CharactersFilter = .all

        var allCharactersCurrentSearchText = ""
        var allCharactersFinalSearchQuery = ""
        var hasUserChangedAllCharactersSearch = false
        
        var favoritesSearchText = ""

        var showAllCharactersLoading = false
        var isLoadingNextPage = false
        
        var showFavoritesLoading = false

        var allCharactersErrorText: String?
        var favoriteCharactersErrorText: String?
        
        var filteredFavoritesCharacters: [Character] {
            return favoriteCharacters.filter { character in
                favoritesSearchText.isEmpty ||
                character.name.localizedCaseInsensitiveContains(favoritesSearchText)
            }
        }
        var hasEmptyFavoritesSearchResults: Bool {
            !favoritesSearchText.isEmpty && filteredFavoritesCharacters.isEmpty
        }
    }

    enum Action {
        case loadFirstCharacters(shouldUseMainLoader: Bool)
        case nextCharactersRequired

        case loadFavoriteCharacters(shouldUseMainLoader: Bool)

        case firstCharactersResponse(Result<CharactersResponse, APIError>)
        case nextCharactersResponse(Result<CharactersResponse, APIError>)

        case favoriteCharactersResponse(Result<[Character], APIError>)

        case filterChanged(CharactersFilter)
        case refreshCharacters
        case retryCharacters
        case searchChanged(String)
        case searchChangeDebounced
    }

    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case let .loadFirstCharacters(shouldUseMainLoader):
         
                state.showAllCharactersLoading = shouldUseMainLoader
                state.allCharactersErrorText = nil
                state.nextPageURL = nil
                
                let query = state.allCharactersFinalSearchQuery == "" ? nil : state.allCharactersFinalSearchQuery

                return .run { send in
                    do {
                        let response = try await apiClient.fetchFirstCharacters(query)
                        await send(.firstCharactersResponse(.success(response)))
                    } catch let error as APIError {
                        await send(.firstCharactersResponse(.failure(error)))
                    } catch {
                        await send(.firstCharactersResponse(.failure(.unknown)))
                    }
                }

            case .nextCharactersRequired:
                guard let nextPageURL = state.nextPageURL else { return .none }
                
                state.isLoadingNextPage = true

                return .run { send in
                    do {
                        let response = try await apiClient.fetchNextCharacters(nextPageURL)
                        await send(.nextCharactersResponse(.success(response)))
                    } catch let error as APIError {
                        await send(.nextCharactersResponse(.failure(error)))
                    } catch {
                        await send(.nextCharactersResponse(.failure(.unknown)))
                    }
                }

            case let .loadFavoriteCharacters(shouldUseMainLoader):
                let ids = Array(favoritesStorage.load())
            
                if ids.isEmpty {
                    state.favoriteCharacters.removeAll()
                    return .none
                }
                state.favoriteCharactersErrorText = nil
                state.showFavoritesLoading = shouldUseMainLoader

                return .run { send in
                    do {
                        let characters = try await apiClient.fetchCharacters(ids)
                        await send(.favoriteCharactersResponse(.success(characters)))
                    } catch let error as APIError {
                        await send(.favoriteCharactersResponse(.failure(error)))
                    } catch {
                        await send(.favoriteCharactersResponse(.failure(.unknown)))
                    }
                }

            case let .firstCharactersResponse(.success(response)):
                state.showAllCharactersLoading = false
                state.allCharacters = response.results
                state.nextPageURL = response.info.next
                return .none

            case let .firstCharactersResponse(.failure(error)):
                state.showAllCharactersLoading = false
                state.allCharactersErrorText = error.uiMessage
                return .none

            case let .nextCharactersResponse(.success(response)):
                state.isLoadingNextPage = false
                state.allCharacters.append(contentsOf: response.results)
                state.nextPageURL = response.info.next
                return .none

            case let .nextCharactersResponse(.failure(error)):
                state.isLoadingNextPage = false
                state.allCharactersErrorText = error.uiMessage
                return .none

            case let .favoriteCharactersResponse(.success(characters)):
                withAnimation {
                    state.showFavoritesLoading = false
                    state.favoriteCharacters = characters
                }
                return .none
                
            case let .favoriteCharactersResponse(.failure(error)):
                state.showFavoritesLoading = false
                state.favoriteCharactersErrorText = error.uiMessage
                return .none
                
            case let .filterChanged(filter):
                state.selectedFilter = filter

                switch filter {
                case .all:
                    return .none
                case .favorites:
                    return .send(.loadFavoriteCharacters(shouldUseMainLoader: true))
                }
                
            case .refreshCharacters:
                switch state.selectedFilter {
                case .all:
                    return .send(.loadFirstCharacters(shouldUseMainLoader: false))
                case .favorites:
                    return .send(.loadFavoriteCharacters(shouldUseMainLoader: false))
                }
            case .retryCharacters:
                switch state.selectedFilter {
                case .all:
                    return .send(.loadFirstCharacters(shouldUseMainLoader: true))
                case .favorites:
                    return .send(.loadFavoriteCharacters(shouldUseMainLoader: true))
                }

            case let .searchChanged(text):
                switch state.selectedFilter {
                case .all:
                    state.allCharactersCurrentSearchText = text
                    state.hasUserChangedAllCharactersSearch = true
                case .favorites:
                    state.favoritesSearchText = text
                }
                return .none

            case .searchChangeDebounced:
                state.allCharactersFinalSearchQuery = state.allCharactersCurrentSearchText
                return .send(.loadFirstCharacters(shouldUseMainLoader: true))
            }
        }
    }
}
