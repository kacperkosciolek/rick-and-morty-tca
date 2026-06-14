//
//  FavoritesStorageDependency.swift
//  RickAndMorty
//
//  Created by Kacper Kościółek on 6/12/26.
//

import Foundation
import ComposableArchitecture

struct FavoritesStorageDependency {
    var load: @Sendable () -> Set<Int>
    var save: @Sendable (_ ids: Set<Int>) -> Void
}
extension FavoritesStorageDependency: DependencyKey {
    static let liveValue = FavoritesStorageDependency(
        load: FavoritesStorage.load,
        save: FavoritesStorage.save
    )
}
extension DependencyValues {
    var favoritesStorage: FavoritesStorageDependency {
        get { self[FavoritesStorageDependency.self] }
        set { self[FavoritesStorageDependency.self] = newValue }
    }
}
