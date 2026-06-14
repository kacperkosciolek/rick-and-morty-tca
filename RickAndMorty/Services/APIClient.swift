//
//  APIClient.swift
//  RickAndMorty
//
//  Created by Kacper Kościółek on 6/9/26.
//

import Foundation

struct APIClient {
    func fetchFirstCharacters(filter: String?) async throws -> CharactersResponse {

        var firstPageURL = "https://rickandmortyapi.com/api/character"
        if let filter { firstPageURL = "\(firstPageURL)/?name=\(filter)" }

        let (data, statusCode) = try await makeRequest(urlString: firstPageURL)

        if statusCode == 404 && filter != nil {
            return CharactersResponse(
                info: Info(count: 0, pages: 0, next: nil, prev: nil),
                results: []
            )
        }
        if statusCode != 200 {
            throw APIError.serverError(statusCode)
        }
        do {
            return try JSONDecoder().decode(CharactersResponse.self, from: data)
        } catch {
            throw APIError.decodingError
        }
    }
    
    func fetchNextCharacters(pageURL: String) async throws -> CharactersResponse {
        try await fetch(from: pageURL)
    }
    
    func fetchEpisode(url: String) async throws -> Episode {
        try await fetch(from: url)
    }
    
    func fetchCharacters(ids: [Int]) async throws -> [Character] {
        guard !ids.isEmpty else { return [] }
        let url = "https://rickandmortyapi.com/api/character/\(ids)"
        return try await fetch(from: url)
    }
    
    private func makeRequest(urlString: String) async throws -> (Data, Int) {
        guard let url = URL(string: urlString) else {
            throw APIError.invalidURL
        }
        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        return (data, httpResponse.statusCode)
    }
    private func fetch<T: Decodable>(from urlString: String) async throws -> T {
        let (data, statusCode) = try await makeRequest(urlString: urlString)

        if statusCode != 200 {
            throw APIError.serverError(statusCode)
        }
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw APIError.decodingError
        }
    }
}
