//
//  CharacterStatus.swift
//  RickAndMorty
//
//  Created by Kacper Kościółek on 6/10/26.
//

import SwiftUI

enum CharacterStatus: String, Decodable, Equatable {
    case alive = "Alive"
    case dead = "Dead"
    case unknown = "unknown"

    var title: String {
        switch self {
        case .alive:
            return "Alive"
        case .dead:
            return "Dead"
        case .unknown:
            return "Unknown"
        }
    }
    var color: Color {
        switch self {
        case .alive:
            return .green
        case .dead:
            return .red
        case .unknown:
            return .gray
        }
    }
    var systemImage: String {
        switch self {
        case .alive:
            return "waveform.path.ecg"
        case .dead:
            return "xmark"
        case .unknown:
            return "questionmark"
        }
    }
}
