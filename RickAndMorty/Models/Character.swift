//
//  Character.swift
//  RickAndMorty
//
//  Created by Kacper Kościółek on 6/9/26.
//

import Foundation

struct Character: Identifiable, Decodable, Equatable {
    let id: Int
    let name: String
    let status: CharacterStatus
    let species: String
    let type: String
    let gender: String
    let origin: CharacterOrigin
    let location: CharacterLocation
    let image: String
    let episode: [String]
    let url: String
    let created: String
}

