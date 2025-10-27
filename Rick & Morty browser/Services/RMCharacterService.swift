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
     let session: URLSession = .shared
    private let baseUrl = "https://rickandmortyapi.com/api/character"
    
    func fetchCharacters(page: Int, completion: @escaping (Result<RMCharactersPage,Error>) -> Void) {
        let url = baseUrl + "?page=\(page)"
        
        guard let url = URL(string: url) else {return}
        
        session.dataTask(with: url) { (data, response, error) in
            if let error = error {
                completion(.failure(error))
                return
            }
            guard let http = response as? HTTPURLResponse else {
                completion(.failure(NSError(domain: "NoHTTP", code: -1)))
                return
            }
            guard (200...299).contains(http.statusCode) , let data = data else {
                let body = String(data: data ?? Data(), encoding: .utf8) ?? "<nil>"
                let err = NSError(domain: "BadStatus",
                                  code: http.statusCode,
                                  userInfo: [NSLocalizedDescriptionKey: "HTTP \(http.statusCode)",
                                             "body": body.prefix(400)])
                completion(.failure(err))
                return
            }
            do {
                let decoder = JSONDecoder()
                decoder.keyDecodingStrategy = .convertFromSnakeCase
                let page = try JSONDecoder().decode(RMCharactersPage.self, from: data)
                completion(.success(page))
            } catch {
                switch error{
                case let DecodingError.dataCorrupted(ctx):
                    print("Decoding dataCorrupted:", ctx.debugDescription, "path:", ctx.codingPath)
                case let DecodingError.keyNotFound(key, ctx):
                    print("Decoding keyNotFound:", key.stringValue, "path:", ctx.codingPath)
                case let DecodingError.typeMismatch(type, ctx):
                    print("Decoding typeMismatch:", type, "path:", ctx.debugDescription)
                case let DecodingError.valueNotFound(value, ctx):
                    print("Decoding valueNotFound:", value, "path:", ctx.codingPath)
                default:
                    break
                    }
                print("Raw body:", String(data: data, encoding: .utf8)?.prefix(500) ?? "nil")
                completion(.failure(error))
            }
            
        }.resume()
    }
    
    
}
