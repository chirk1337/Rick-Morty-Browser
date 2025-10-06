//
//  RMCharacterService.swift
//  Rick & Morty Browser
//
//  Created by Анатолий Чириков on 24.09.2025.
//

import Foundation

protocol RMCharacterServicing {
    func fetchCharacters(page: Int, completion: @escaping (Result<RMCharactersPage,Error>) -> Void)
}

final class RMCharacterService: RMCharacterServicing {
    private let session: URLSession = .shared
    private let baseUrl = "https://rickandmortyapi.com/api/character"
    
    func fetchCharacters(page: Int, completion: @escaping (Result<RMCharactersPage,Error>) -> Void) {
        let url = baseUrl + "?page=\(page)"
        
        guard let url = URL(string: url) else {return}
        
        session.dataTask(with: url) { (data, _, error) in
            if let error = error {
                completion(.failure(error))
                return
            }
            guard let data = data else {
                completion(.failure(NSError(domain: "NoData", code: -1)))
                return
            }
            do {
                let page = try JSONDecoder().decode(RMCharactersPage.self, from: data)
                completion(.success(page))
            } catch {
                completion(.failure(error))
            }
            
        }.resume()
    }
    
    
}
