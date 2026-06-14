//
//  CharactersFilter.swift
//  RickAndMorty
//
//  Created by Kacper Kościółek on 6/9/26.
//

import Foundation

enum CharactersFilter: String, CaseIterable, Equatable {
    case all
    case favorites

    var title: String {
        switch self {
        case .all:
            return "All"
        case .favorites:
            return "Favorites"
        }
    }
}
