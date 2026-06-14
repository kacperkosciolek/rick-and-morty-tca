//
//  CharacterDetailsView.swift
//  RickAndMorty
//
//  Created by Kacper Kościółek on 6/9/26.
//

import SwiftUI
import ComposableArchitecture

struct CharacterDetailsView: View {
    let store: StoreOf<CharacterDetailsFeature>
    
    private var character: Character { store.character }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 36) {
                headerView
                episodeListView
            }
            .padding()
        }
        .onAppear {
            store.send(.loadFavoriteStatus)
        }
        .background(Color("AppBackground"))
        .navigationTitle(character.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    store.send(.toggleFavoriteStatus)
                } label: {
                    Image(systemName: store.isFavorite ? "heart.fill" : "heart")
                        .foregroundStyle(store.isFavorite ? .red : Color(.label))
                }
            }
        }
    }
    private var headerView: some View {
        VStack(spacing: 16) {
            CharacterImageView(imageURL: character.image, size: 150)
            
            statusLabel(for: character.status)
            
            HStack(spacing: 16) {
                infoLabel(icon: "figure.stand", title: character.gender)
                infoLabel(icon: "globe.europe.africa.fill", title: character.origin.name)
                infoLabel(icon: "location.fill", title: character.location.name)
            }
            .frame(maxWidth: .infinity, alignment: .center)
        }
    }
    private var episodeListView: some View {
        LazyVStack(spacing: 12) {
            ForEach(character.episode, id: \.self) { episodeURL in
                let episodeID = URL(string: episodeURL)?.lastPathComponent ?? ""
                
                NavigationLink {
                    EpisodeDetailsView(
                        store: Store(
                            initialState: EpisodeDetailsFeature.State(episodeURL: episodeURL)
                        ) {
                            EpisodeDetailsFeature()
                        }
                    )
                } label: {
                    HStack {
                        Text("Odcinek \(episodeID)")
                            .font(.subheadline.bold())
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption.bold())
                            .foregroundStyle(.secondary)
                    }
                    .padding()
                    .foregroundStyle(Color(.label))
                    .background(Color(.systemGray6), in: RoundedRectangle(cornerRadius: 12))
                }
            }
        }
    }
    private func statusLabel(for status: CharacterStatus) -> some View {
        HStack(spacing: 4) {
            Image(systemName: status.systemImage)
                .foregroundStyle(status.color)

            Text(status.title)
                .foregroundStyle(status.color)
        }
        .fontWeight(.bold)
    }
    private func infoLabel(icon: String, title: String) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon)
                .foregroundStyle(.secondary)

            Text(title)
                .lineLimit(2)
        }
        .font(.caption2.weight(.semibold))
    }
}

#Preview {
    CharacterDetailsView(
        store: Store(
            initialState: CharacterDetailsFeature.State(
                character: Character(
                    id: 1,
                    name: "Rick",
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
                    episode: [
                        "https://rickandmortyapi.com/api/episode/1",
                        "https://rickandmortyapi.com/api/episode/2"
                    ],
                    url: "",
                    created: ""
                )
            ),
            reducer: {
                CharacterDetailsFeature()
            }
        )
    )
}

