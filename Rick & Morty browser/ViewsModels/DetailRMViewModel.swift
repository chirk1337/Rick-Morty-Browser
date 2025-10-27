//
//  DetailRMViewModel.swift
//  Rick & Morty Browser
//
//  Created by Анатолий Чириков on 23.09.2025.
//

import Foundation

struct DetailRMViewModel {
    let id: Int
    let name: String
    let status: String
    let species: String
    let gender: String
    let image: URL
    let episodesIDs: [Int]
}

extension DetailRMViewModel {
    init(character: RMCharacter) {
        self.init(id: character.id,
                  name: character.name,
                  status: character.status.rawValue,
                  species: character.species,
                  gender: character.gender.rawValue,
                  image: character.image,
                  episodesIDs: character.episode.compactMap{ Int($0.lastPathComponent)})
    }
}
