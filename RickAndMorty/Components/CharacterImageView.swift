//
//  CharacterImageView.swift
//  RickAndMorty
//
//  Created by Kacper Kościółek on 6/10/26.
//

import SwiftUI

struct CharacterImageView: View {
    let imageURL: String
    let size: CGFloat

    var body: some View {
        AsyncImage(url: URL(string: imageURL)) { phase in
            switch phase {
            case let .success(image):
                image
                    .resizable()
                    .scaledToFill()
            case .failure:
                Image(systemName: "person.fill.questionmark")
                    .font(.title)
                    .foregroundStyle(.secondary)
            case .empty:
                ProgressView()
            default:
                EmptyView()
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
    }
}

#Preview {
    CharacterImageView(imageURL: "https://rickandmortyapi.com/api/character/avatar/1.jpeg", size: 50)
}
