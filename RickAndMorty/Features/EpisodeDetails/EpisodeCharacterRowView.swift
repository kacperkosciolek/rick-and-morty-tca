//
//  EpisodeCharacterRowView.swift
//  RickAndMorty
//
//  Created by Kacper Kościółek on 6/10/26.
//

import SwiftUI

struct EpisodeCharacterRowView: View {
    let character: Character
    
    var body: some View {
        HStack(spacing: 12) {
            CharacterImageView(imageURL: character.image, size: 40)
            Text(character.name)
                .font(.subheadline)
            Spacer()
        }
    }
}

#Preview {
    EpisodeCharacterRowView(character: Character(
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
        episode: [],
        url: "",
        created: ""
    ))
}
