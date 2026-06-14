//
//  CaharactersResponse.swift
//  RickAndMorty
//
//  Created by Kacper Kościółek on 6/9/26.
//

import Foundation

struct CharactersResponse: Decodable, Equatable {
    let info: Info
    let results: [Character]
}
struct Info: Decodable, Equatable {
    let count: Int
    let pages: Int
    let next: String?
    let prev: String?
}
