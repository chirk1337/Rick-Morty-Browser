//
//  FavoriteStoring.swift
//  Rick & Morty browser
//
//  Created by Анатолий Чириков on 02.10.2025.
//

import Foundation

protocol FavoriteStoring {
    func isFavorite(id: Int) -> Bool
    func addFavorite(_ item: DetailRMViewModel)
    func removeFavorite(id: Int)
    func allFavorites() -> [DetailRMViewModel]
}

enum FavoriteEvent {
    case added(id: Int), remove(id: Int)
}

extension Notification.Name {
    static let favoriteChanged = Notification.Name("favoriteChanged")
}
