//
//  RMCharacter.swift
//  Rick & Morty Browser
//
//  Created by Анатолий Чириков on 23.09.2025.
//

import Foundation

struct RMCharacter: Decodable, Hashable {
    let id: Int
    let name: String
    let status: Status
    let species: String
    let gender: Gender
    let image: URL
    let episode: [URL]

    enum Status: String, Decodable {
        case alive = "Alive"
        case dead = "Dead"
        case unknown = "unknown"
    }

    enum Gender: String, Decodable {
        case female = "Female"
        case male = "Male"
        case genderless = "Genderless"
        case unknown = "unknown"
    }
}

struct RMCharactersPage: Decodable {
    struct Info: Decodable {
        let count: Int
        let pages: Int
        let next: URL?
        let prev: URL?
    }
    let info: Info
    let results: [RMCharacter]
}
