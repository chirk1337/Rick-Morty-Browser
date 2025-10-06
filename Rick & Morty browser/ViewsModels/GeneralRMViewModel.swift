//
//  GeneralRMViewModel.swift
//  Rick & Morty Browser
//
//  Created by Анатолий Чириков on 23.09.2025.
//

import Foundation

struct GeneralRMViewModel {
    let name: String
    let image: URL
    
}
extension GeneralRMViewModel {
    init(character: RMCharacter) {
        self.init(name: character.name, image: character.image)
    }
}
