//
//  FavoritiesStorage.swift
//  RickAndMorty
//
//  Created by Kacper Kościółek on 6/9/26.
//

import Foundation

enum FavoritesStorage {
    private static let key = "favoriteCharacterIDs"

    static func load() -> Set<Int> {
        let ids = UserDefaults.standard.array(forKey: key) as? [Int] ?? []
        return Set(ids)
    }
    static func save(_ ids: Set<Int>) {
        UserDefaults.standard.set(Array(ids), forKey: key)
    }
}
