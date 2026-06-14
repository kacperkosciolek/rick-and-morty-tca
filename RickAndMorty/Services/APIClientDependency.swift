//
//  APIClientDependency.swift
//  RickAndMorty
//
//  Created by Kacper Kościółek on 6/12/26.
//

import ComposableArchitecture

struct APIClientDependency {
    var fetchFirstCharacters: @Sendable (_ filter: String?) async throws -> CharactersResponse
    var fetchNextCharacters: @Sendable (_ pageURL: String) async throws -> CharactersResponse
    var fetchEpisode: @Sendable (_ url: String) async throws -> Episode
    var fetchCharacters: @Sendable (_ ids: [Int]) async throws -> [Character]
}
extension APIClientDependency: DependencyKey {
    static let liveValue: APIClientDependency = {
        let apiClient = APIClient()
        return APIClientDependency(
            fetchFirstCharacters: apiClient.fetchFirstCharacters,
            fetchNextCharacters: apiClient.fetchNextCharacters,
            fetchEpisode: apiClient.fetchEpisode,
            fetchCharacters: apiClient.fetchCharacters
        )
    }()
}
extension DependencyValues {
    var apiClient: APIClientDependency {
        get { self[APIClientDependency.self] }
        set { self[APIClientDependency.self] = newValue }
    }
}
