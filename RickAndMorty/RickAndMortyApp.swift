//
//  RickAndMortyApp.swift
//  RickAndMorty
//
//  Created by Kacper Kościółek on 6/9/26.
//

import ComposableArchitecture
import SwiftUI

@main
struct RickAndMortyApp: App {
    var body: some Scene {
        WindowGroup {
            CharactersListView(
                store: Store(
                    initialState: CharactersListFeature.State()
                ) {
                    CharactersListFeature()
                }
            )
        }
    }
}

