//
//  PortalRingView.swift
//  Rick & Morty browser
//
//  Created by Анатолий Чириков on 06.10.2025.
//

import UIKit

final class PortalRingView: UIView {
    private let rotatingLayer = CALayer()
    private let gradient = CAGradientLayer()
    private let ring = CAShapeLayer()

    var lineWidth: CGFloat = 8 {
        didSet { setNeedsLayout() }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false

        gradient.colors = [RMTheme.portal1.cgColor,
                           RMTheme.portal2.cgColor,
                           RMTheme.portal3.cgColor,
                           RMTheme.portal2.cgColor,
                           RMTheme.portal1.cgColor]
        gradient.startPoint = CGPoint(x: 0, y: 0)
        gradient.endPoint = CGPoint(x: 1, y: 1)

        ring.fillColor = UIColor.clear.cgColor
        ring.strokeColor = UIColor.white.cgColor
        ring.lineWidth = lineWidth
        ring.lineCap = .round

        // Glow
        ring.shadowColor = RMTheme.portal2.cgColor
        ring.shadowRadius = 22
        ring.shadowOpacity = 0.45
        ring.shadowOffset = CGSize(width: 0, height: 8)

        layer.addSublayer(rotatingLayer)
        rotatingLayer.addSublayer(gradient)
        gradient.mask = ring

        // Slow infinite rotation
        let anim = CABasicAnimation(keyPath: "transform.rotation.z")
        anim.fromValue = 0
        anim.toValue = CGFloat.pi * 2
        anim.duration = 12
        anim.repeatCount = .infinity
        rotatingLayer.add(anim, forKey: "spin")
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func layoutSubviews() {
        super.layoutSubviews()
        rotatingLayer.frame = bounds
        gradient.frame = rotatingLayer.bounds
        let inset = lineWidth / 2 + 2
        let rect = bounds.insetBy(dx: inset, dy: inset)
        ring.frame = gradient.bounds
        ring.path = UIBezierPath(ovalIn: rect).cgPath
        ring.lineWidth = lineWidth
    }
}

