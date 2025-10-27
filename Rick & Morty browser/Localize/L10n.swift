//
//  L10n.swift
//  Rick & Morty browser
//
//  Created by Анатолий Чириков on 06.10.2025.
//

import Foundation

enum L10n {
    // General
    static var appTitle: String { String(localized: "general.title") }
    static var errorTitle: String { String(localized: "general.error")}
    static var ok: String { String(localized: "general.ok") }
    static var retry: String { String(localized: "general.retry") }

    // Favorites
    static var favoritesTitle: String { String(localized: "favorites.title") }
    static var favoritesEmpty: String { String(localized: "favorites.empty") }

    // Detail
    static var detailSpecies: String { String(localized: "detail.species") }
    static var detailGender: String { String(localized: "detail.gender") }
    static var detailOpenPortal: String { String(localized: "detail.open_portal") }
    static var detailShare: String { String(localized: "detail.share") }

    // Episodes
    static var episodesTitle: String { String(localized: "episodes.title") }
    static var episodesNone: String { String(localized: "episodes.none") }
    static func episodesCount(_ n: Int) -> String {
        // plural из .xcstrings
        String.localizedStringWithFormat(String(localized: "episodes.count"), n)
    }

    // Пример «сквозной» локализации произвольного статуса, если понадобится
    static var statusAlive: String{ String(localized: "status.alive")}
    static func status(_ raw: String) -> String {
        // Поищем ключ "status.<raw>" — вернём исходное, если перевода нет
        let key = "status.\(raw.lowercased())"
        let localized = String(localized: String.LocalizationValue(key))
        return localized == key ? raw : localized
    }
}
