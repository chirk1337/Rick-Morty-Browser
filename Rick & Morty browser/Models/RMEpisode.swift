//
//  RMEpisode.swift
//  Rick & Morty browser
//
//  Created by Анатолий Чириков on 01.10.2025.
//

import Foundation


struct RMEpisode: Decodable, Hashable {
    let id: Int
    let name: String
    let episode: String
    let airDate: String
    
    private enum CodingKeys: String, CodingKey {
        case id, name, episode
        case airDate = "air_date"
    }
}
