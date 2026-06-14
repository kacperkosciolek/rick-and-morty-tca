//
//  CharactersListView.swift
//  RickAndMorty
//
//  Created by Kacper Kościółek on 6/9/26.
//

import SwiftUI
import ComposableArchitecture

struct CharactersListView: View {
    let store: StoreOf<CharactersListFeature>
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                filterPickerView
                
                switch store.selectedFilter {
                case .all:
                    allCharactersContent
                case .favorites:
                    favoriteCharactersContent
                }
            }
            .background(Color("AppBackground"))
            .navigationTitle("Characters")
            .searchable(
                text: Binding(
                    get: {
                        switch store.selectedFilter {
                        case .all:
                            return store.allCharactersCurrentSearchText
                        case .favorites:
                            return store.favoritesSearchText
                        }
                    }, set: { text in
                        store.send(.searchChanged(text))
                    }
                ),
                prompt: "Search"
            )
            .task {
                guard store.allCharacters.isEmpty else { return }
                store.send(.loadFirstCharacters(shouldUseMainLoader: true))
            }
            .task(id: store.allCharactersCurrentSearchText) {
                guard store.selectedFilter == .all else { return }
                
                guard store.hasUserChangedAllCharactersSearch else { return }
                
                await debounceSearchChange()
            }
            .refreshable {
                await store.send(.refreshCharacters).finish()
            }
            .onAppear {
                if store.selectedFilter == .favorites {
                    store.send(.loadFavoriteCharacters(shouldUseMainLoader: true))
                }
            }
        }
    }
    
    @ViewBuilder
    private var allCharactersContent: some View {
        if store.showAllCharactersLoading {
            DataLoadingView()
        } else if let errorMessage = store.allCharactersErrorText {
            ErrorView(message: errorMessage) {
                store.send(.retryCharacters)
            }
        } else if store.allCharacters.isEmpty {
            noSearchResultsView
        } else {
            allCharactersList
        }
    }
    
    @ViewBuilder
    private var favoriteCharactersContent: some View {
        if store.showFavoritesLoading {
            DataLoadingView()
        } else if let errorMessage = store.favoriteCharactersErrorText {
            ErrorView(message: errorMessage) {
                store.send(.retryCharacters)
            }
        } else if store.favoriteCharacters.isEmpty {
            noFavoritesView
        } else if store.hasEmptyFavoritesSearchResults {
            noSearchResultsView
        } else {
            favoriteCharactersList
        }
    }
    
    private func debounceSearchChange() async {
        try? await Task.sleep(for: .milliseconds(400))
        guard !Task.isCancelled else { return }
        await store.send(.searchChangeDebounced).finish()
    }
    
    private var filterPickerView: some View {
        Picker("Filter", selection: Binding(
            get: { store.selectedFilter },
            set: { store.send(.filterChanged($0)) }
        )) {
            ForEach(CharactersFilter.allCases, id: \.self) { filter in
                Text(filter.title)
                    .tag(filter)
            }
        }
        .pickerStyle(.segmented)
        .padding(.horizontal)
    }

    private var allCharactersList: some View {
        List {
            ForEach(store.allCharacters) { character in
                NavigationLink {
                    CharacterDetailsView(store: Store(
                        initialState: CharacterDetailsFeature.State(character: character),
                        reducer: { CharacterDetailsFeature() }
                    ))
                } label: {
                    CharactersListRowView(character: character)
                }
                .onAppear {
                    if character.id == store.allCharacters.last?.id {
                        print("on appear")
                        store.send(.nextCharactersRequired)
                    }
                }
                .listRowBackground(Color("AppBackground"))
            }
            if store.isLoadingNextPage {
                ProgressView()
                    .frame(maxWidth: .infinity, alignment: .center)
                    .listRowSeparator(.hidden)
            }
        }
        .listStyle(.plain)
    }
    
    private var favoriteCharactersList: some View {
        List {
            ForEach(store.filteredFavoritesCharacters) { character in
                NavigationLink {
                    CharacterDetailsView(store: Store(
                        initialState: CharacterDetailsFeature.State(character: character),
                        reducer: { CharacterDetailsFeature() }
                    ))
                } label: {
                    CharactersListRowView(character: character)
                }
                .listRowBackground(Color("AppBackground"))
            }
        }
        .listStyle(.plain)
    }
    private var noSearchResultsView: some View {
        ContentUnavailableView(
            "No characters found",
            systemImage: "magnifyingglass",
            description: Text("Try searching for another name.")
        )
    }
    private var noFavoritesView: some View {
        VStack {
            Spacer()
            Text("No favorites yet.")
                .font(.headline)
            Spacer()
        }
    }
}
#Preview {
    CharactersListView(
        store: Store(
            initialState: CharactersListFeature.State(
                allCharacters: [
                    Character(
                        id: 1,
                        name: "Rick",
                        status: .alive,
                        species: "Human",
                        type: "",
                        gender: "Male",
                        origin: CharacterOrigin(name: "Earth", url: ""),
                        location: CharacterLocation(name: "Citadel of Ricks", url: ""),
                        image: "https://rickandmortyapi.com/api/character/avatar/1.jpeg",
                        episode: [],
                        url: "",
                        created: ""
                    )
                ]
            ),
            reducer: {
                CharactersListFeature()
            }
        )
    )
}
