//
//  EpisodeDetailsFeatureTests.swift
//  RickAndMortyTests
//
//  Created by Kacper Kościółek on 6/14/26.
//

import Testing
import ComposableArchitecture
@testable import RickAndMorty


@MainActor
struct EpisodeDetailsFeatureTests {
    
    @Test
    func loadEpisodeSuccessStartsLoadingCharacters() async {
        let episode = Episode(
            id: 1,
            name: "episode",
            airDate: "",
            episode: "",
            characters: [
                "https://rickandmortyapi.com/api/character/1",
                "https://rickandmortyapi.com/api/character/2"
            ],
            url: "",
            created: ""
        )
        let characters = [
            Character(id: 1,
                      name: "Rick",
                      status: .alive,
                      species: "",
                      type: "",
                      gender: "",
                      origin: .init(name: "", url: ""),
                      location: .init(name: "", url: ""),
                      image: "",
                      episode: [],
                      url: "",
                      created: ""),
            Character(id: 2,
                      name: "Morty",
                      status: .alive,
                      species: "",
                      type: "",
                      gender: "",
                      origin: .init(name: "", url: ""),
                      location: .init(name: "", url: ""),
                      image: "",
                      episode: [],
                      url: "",
                      created: "")
        ]
        
        let store = TestStore(
            initialState: EpisodeDetailsFeature.State(
                episodeURL: "https://rickandmortyapi.com/api/episode/1"
            )
        ) {
            EpisodeDetailsFeature()
        } withDependencies: {
            $0.apiClient.fetchEpisode = { url in
                return episode
            }
            $0.apiClient.fetchCharacters = { ids in
                return characters
            }
        }
        await store.send(.loadEpisode) {
            $0.isEpisodeLoading = true
            $0.episodeErrorText = nil
        }
        await store.receive(.episodeResponse(.success(episode))) {
            $0.isEpisodeLoading = false
            $0.episode = episode
            $0.episodeErrorText = nil
        }
        
        await store.receive(.loadCharacters([1, 2])) {
            $0.isLoadingCharacters = true
            $0.charactersErrorText = nil
        }
        
        await store.receive(.charactersResponse(.success(characters))) {
            $0.isLoadingCharacters = false
            $0.characters = characters
            $0.charactersErrorText = nil
        }
    }
   
    
    @Test
    func loadCharactersFailureShowsError() async {
        let store = TestStore(
            initialState: EpisodeDetailsFeature.State(
                episodeURL: "https://rickandmortyapi.com/api/episode/1"
            )
        ) {
            EpisodeDetailsFeature()
        } withDependencies: {
            $0.apiClient.fetchCharacters = { _ in
                throw APIError.serverError(500)
            }
        }
        await store.send(.loadCharacters([1, 2])) {
            $0.isLoadingCharacters = true
            $0.charactersErrorText = nil
        }
        await store.receive(.charactersResponse(.failure(.serverError(500)))) {
            $0.isLoadingCharacters = false
            $0.charactersErrorText = APIError.serverError(500).uiMessage
        }
    }
    
    @Test
    func loadEpisodeFailureShowsError() async {
        let store = TestStore(
            initialState: EpisodeDetailsFeature.State(
                episodeURL: "https://rickandmortyapi.com/api/episode/1"
            )
        ) {
            EpisodeDetailsFeature()
        } withDependencies: {
            $0.apiClient.fetchEpisode = { _ in
                throw APIError.serverError(500)
            }
        }
        await store.send(.loadEpisode) {
            $0.isEpisodeLoading = true
            $0.episodeErrorText = nil
        }
        await store.receive(.episodeResponse(.failure(.serverError(500)))) {
            $0.isEpisodeLoading = false
            $0.episodeErrorText = APIError.serverError(500).uiMessage
        }
    }
}
