//
//  RMTheme.swift
//  Rick & Morty browser
//
//  Created by Анатолий Чириков on 06.10.2025.
//

import UIKit

enum RMTheme {
    static let bg1 = UIColor(hex: "#0B0F14")
    static let bg2 = UIColor(hex: "#111827")
    static let portal1 = UIColor(hex: "#7CFF6B")
    static let portal2 = UIColor(hex: "#2EF2A7")
    static let portal3 = UIColor(hex: "#00E676")
    static let plasmaPurple = UIColor(hex: "#7E57C2")
    static let acidYellow = UIColor(hex: "#D4FF00")
    static let dangerRed = UIColor(hex: "#FF4D6D")

    static func statusColor(for status: String) -> UIColor {
        switch status.lowercased() {
        case "alive":   return portal2
        case "dead":    return dangerRed
        default:        return UIColor.systemGray
        }
    }
}
