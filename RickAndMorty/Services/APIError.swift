//
//  APIError.swift
//  RickAndMorty
//
//  Created by Kacper Kościółek on 6/9/26.
//

import Foundation

enum APIError: Error, Equatable {
    case invalidURL
    case invalidResponse
    case serverError(Int)
    case decodingError
    case unknown
}
extension APIError {
    var uiMessage: String {
        switch self {
        case .invalidURL:
            return "Failed to load data: Invalid URL."
        case .invalidResponse:
            return "Failed to load data: Invalid response."
        case let .serverError(code):
            if code == 429 {
                return "Too many requests. Try again in a moment."
            } else {
                return "Server error: \(code)."
            }
        case .decodingError:
            return "Failed to decode data."
        case .unknown:
            return "Unknown error."
        }
    }
}
