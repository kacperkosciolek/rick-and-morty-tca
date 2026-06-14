//
//  CharactersListRowView.swift
//  RickAndMorty
//
//  Created by Kacper Kościółek on 6/9/26.
//

import SwiftUI

struct CharactersListRowView: View {
    let character: Character
    
    var body: some View {
        HStack(spacing: 12) {
            CharacterImageView(imageURL: character.image, size: 60)

            VStack(alignment: .leading, spacing: 12) {
                Text(character.name)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                Text(character.location.name)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
    }
}
#Preview {
    CharactersListRowView(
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
            episode: [],
            url: "",
            created: ""
        )
    )
    .padding()
}
