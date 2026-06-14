//
//  EpisodeDetailsView.swift
//  RickAndMorty
//
//  Created by Kacper Kościółek on 6/9/26.
//

import ComposableArchitecture
import SwiftUI

struct EpisodeDetailsView: View {
    let store: StoreOf<EpisodeDetailsFeature>
    
    var body: some View {
        content
            .navigationTitle("Episode")
            .navigationBarTitleDisplayMode(.inline)
            .task {
                store.send(.loadEpisode)
            }
    }
    
    @ViewBuilder
    private var content: some View {
        if store.isEpisodeLoading {
            DataLoadingView()
        } else if let errorText = store.episodeErrorText {
            ErrorView(message: errorText) {
                store.send(.retryEpisode)
            }
        } else if let episode = store.episode {
            episodeContent(episode: episode)
        } else {
            ContentUnavailableView("No episodes found.", systemImage: "tv")
        }
    }
    
    private func episodeContent(episode: Episode) -> some View {
        List {
            Section {
                infoRow(title: "Name", value: episode.name)
                infoRow(title: "Air date", value: episode.airDate)
                infoRow(title: "Episode", value: episode.episode)
            } header: {
                Text("Information")
                    .font(.title2.bold())
            }
            .listRowBackground(Color("AppBackground"))
            
            Section {
                charactersSectionContent
            } header: {
                Text("Characters (\(episode.characters.count))")
                    .font(.title2.bold())
            }
            .listRowBackground(Color("AppBackground"))
            .listSectionSeparator(.hidden)
        }
        .listStyle(.plain)
        .background(Color("AppBackground"))
    }
    
    @ViewBuilder
    private var charactersSectionContent: some View {
        if store.isLoadingCharacters {
            DataLoadingView()
        } else if let errorText = store.charactersErrorText {
            ErrorView(message: errorText) {
                store.send(.retryCharacters)
            }
        } else {
            ForEach(store.characters) { character in
                EpisodeCharacterRowView(character: character)
            }
        }
    }
    private func infoRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(value)
                .fontWeight(.light)
        }
    }
}

#Preview {
    EpisodeDetailsView(
        store: Store(
            initialState: EpisodeDetailsFeature.State(
                episodeURL: "https://rickandmortyapi.com/api/episode/1",
                episode: Episode(
                    id: 1,
                    name: "Name",
                    airDate: "air date",
                    episode: "code",
                    characters: [],
                    url: "",
                    created: ""
                ),
                characters: [
                    Character(
                        id: 1,
                        name: "Rick Sanchez",
                        status: .alive,
                        species: "Human",
                        type: "",
                        gender: "Male",
                        origin: CharacterOrigin(
                            name: "Earth",
                            url: ""
                        ),
                        location: CharacterLocation(
                            name: "Citadel of Ricks",
                            url: ""
                        ),
                        image: "https://rickandmortyapi.com/api/character/avatar/1.jpeg",
                        episode: [],
                        url: "",
                        created: ""
                    )
                ]
            ),
            reducer: {
                EpisodeDetailsFeature()
            }
        )
    )
}

