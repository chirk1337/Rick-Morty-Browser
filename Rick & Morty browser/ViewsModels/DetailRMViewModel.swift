//
//  DetailRMViewModel.swift
//  Rick & Morty Browser
//
//  Created by Анатолий Чириков on 23.09.2025.
//

import Foundation

struct DetailRMViewModel {
    let name: String
    let status: String
    let species: String
    let gender: String
    let image: URL
}

extension DetailRMViewModel {
    init(character: RMCharacter) {
        self.init(name: character.name,
                  status: character.status.rawValue,
                  species: character.species,
                  gender: character.gender.rawValue,
                  image: character.image)
    }
}
