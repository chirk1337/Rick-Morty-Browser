//
//  RMEpisodeServicing.swift
//  Rick & Morty browser
//
//  Created by Анатолий Чириков on 01.10.2025.
//

import Foundation

protocol RMEpisodeServicing {
    func fetchEpisodes(ids: [Int], completion: @escaping (Result<[RMEpisode], Error>) -> Void)
}

extension RMCharacterService: RMEpisodeServicing {
    func fetchEpisodes(ids: [Int], completion: @escaping (Result<[RMEpisode], any Error>) -> Void) {
        let unique = Array(Set(ids)).sorted()
        guard !unique.isEmpty else {
            completion(.success([]))
            return
        }
        let idsString = unique.map(String.init).joined(separator: ",")
        let urlString = "https://rickandmortyapi.com/api/episode/\(idsString)"
        guard let url = URL(string: urlString) else {
            completion(.failure(NSError(domain: "BadURL", code: -1)))
            return
        }
        session.dataTask(with: url) { data, _, error in
            if let error = error { completion(.failure(error))
                return
            }
            guard let data = data else {
                completion(.failure(NSError(domain: "NoData", code: -1)))
                return
            }
            do {
                if let many = try? JSONDecoder().decode([RMEpisode].self, from: data) {
                    completion(.success(many))
                } else {
                    let one = try JSONDecoder().decode(RMEpisode.self, from: data)
                    completion(.success([one]))
                }
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }
}
