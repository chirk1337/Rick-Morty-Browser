//
//  EX+Color.swift
//  Rick & Morty browser
//
//  Created by Анатолий Чириков on 06.10.2025.
//

import UIKit

extension UIColor {
    convenience init(hex: String, alpha: CGFloat = 1.0) {
        var s = hex.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "#", with: "")
        if s.count == 3 { // short form like #0FA
            let r = String(repeating: s[s.startIndex], count: 2)
            let g = String(repeating: s[s.index(after: s.startIndex)], count: 2)
            let b = String(repeating: s[s.index(s.startIndex, offsetBy: 2)], count: 2)
            s = r + g + b
        }
        var v: UInt64 = 0
        Scanner(string: s).scanHexInt64(&v)
        let r = CGFloat((v >> 16) & 0xff) / 255
        let g = CGFloat((v >> 8) & 0xff) / 255
        let b = CGFloat(v & 0xff) / 255
        self.init(red: r, green: g, blue: b, alpha: alpha)
    }
}
