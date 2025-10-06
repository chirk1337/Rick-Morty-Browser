//
//  NeonButton.swift
//  Rick & Morty browser
//
//  Created by Анатолий Чириков on 06.10.2025.
//

import UIKit


final class NeonButton: UIButton {
    private let gradient = CAGradientLayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        layer.cornerRadius = 22
        layer.masksToBounds = true
        setTitleColor(.black, for: .normal)
        titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)

        gradient.colors = [RMTheme.portal1.cgColor, RMTheme.portal2.cgColor]
        gradient.startPoint = CGPoint(x: 0, y: 0)
        gradient.endPoint = CGPoint(x: 1, y: 1)
        layer.insertSublayer(gradient, at: 0)

        layer.shadowColor = RMTheme.portal2.cgColor
        layer.shadowOpacity = 0.45
        layer.shadowRadius = 12
        layer.shadowOffset = CGSize(width: 0, height: 6)
        contentEdgeInsets = UIEdgeInsets(top: 12, left: 16, bottom: 12, right: 16)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradient.frame = bounds
    }

    override var isHighlighted: Bool {
        didSet {
            let scale: CGFloat = isHighlighted ? 0.98 : 1
            UIView.animate(withDuration: 0.12) {
                self.transform = CGAffineTransform(scaleX: scale, y: scale)
                self.layer.shadowOpacity = self.isHighlighted ? 0.2 : 0.45
                self.layer.shadowRadius = self.isHighlighted ? 6 : 12
            }
        }
    }
}
