//
//  EpisodeDetailsFeature.swift
//  RickAndMorty
//
//  Created by Kacper Kościółek on 6/9/26.
//

import ComposableArchitecture
import SwiftUI

@Reducer
struct EpisodeDetailsFeature {
    
    @Dependency(\.apiClient) var apiClient
    
    @ObservableState
    struct State: Equatable {
        
        let episodeURL: String
        
        var episode: Episode?
        
        var characters: [Character] = []
        
        var isEpisodeLoading = false
        var isLoadingCharacters = false
        
        var episodeErrorText: String?
        var charactersErrorText: String?
        
        var characterIDs: [Int] {
            guard let episode else { return [] }
            
            return episode.characters.compactMap { url in
                Int(url.split(separator: "/").last ?? "")
            }
        }
    }
    
    enum Action: Equatable {
        case loadEpisode
        case episodeResponse(Result<Episode, APIError>)
        
        case loadCharacters([Int])
        case charactersResponse(Result<[Character], APIError>)
        
        case retryEpisode
        case retryCharacters
    }
    
    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
                
            case .loadEpisode:
                state.isEpisodeLoading = true
                state.episodeErrorText = nil
                
                let episodeURL = state.episodeURL
                
                return .run { send in
                    do {
                        let episode = try await apiClient.fetchEpisode(episodeURL)
                        await send(.episodeResponse(.success(episode)))
                    } catch let error as APIError {
                        await send(.episodeResponse(.failure(error)))
                    } catch {
                        await send(.episodeResponse(.failure(.unknown)))
                    }
                }
                
            case let .episodeResponse(.success(episode)):
                withAnimation {
                    state.isEpisodeLoading = false
                    state.episode = episode
                    state.episodeErrorText = nil
                }
                return .send(.loadCharacters(state.characterIDs))
                
            case let .episodeResponse(.failure(error)):
                state.isEpisodeLoading = false
                state.episodeErrorText = error.uiMessage
                return .send(.loadCharacters(state.characterIDs))
                
            case let .loadCharacters(ids):
                state.isLoadingCharacters = true
                state.charactersErrorText = nil
                
                return .run { send in
                    do {
                        let characters = try await apiClient.fetchCharacters(ids)
                        await send(.charactersResponse(.success(characters)))
                    } catch let error as APIError {
                        await send(.charactersResponse(.failure(error)))
                    } catch {
                        await send(.charactersResponse(.failure(.unknown)))
                    }
                }
            case .retryEpisode:
                return .send(.loadEpisode)
                
            case .retryCharacters:
                return .send(.loadCharacters(state.characterIDs))
                
            case let .charactersResponse(.success(characters)):
                withAnimation {
                    state.isLoadingCharacters = false
                    state.characters = characters
                    state.charactersErrorText = nil
                }
                return .none
                
            case let .charactersResponse(.failure(error)):
                state.isLoadingCharacters = false
                state.charactersErrorText = error.uiMessage
                return .none
            }
        }
    }
}
