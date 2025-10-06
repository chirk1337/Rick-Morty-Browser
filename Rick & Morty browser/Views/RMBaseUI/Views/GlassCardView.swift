//
//  GlassCardView.swift
//  Rick & Morty browser
//
//  Created by Анатолий Чириков on 06.10.2025.
//

import UIKit
import SnapKit


final class GlassCardView: UIVisualEffectView {
    let contentStack = UIStackView()
    private let border = CAShapeLayer()

    init() {
        super.init(effect: UIBlurEffect(style: .systemThinMaterialDark))
        layer.cornerCurve = .continuous
        layer.cornerRadius = 18
        clipsToBounds = true

        contentView.addSubview(contentStack)
        contentStack.axis = .vertical
        contentStack.spacing = 12
        contentStack.alignment = .fill
        contentStack.distribution = .fill
        contentStack.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(16)
        }

        border.fillColor = UIColor.clear.cgColor
        border.strokeColor = UIColor.white.withAlphaComponent(0.08).cgColor
        border.lineWidth = 1
        layer.addSublayer(border)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func layoutSubviews() {
        super.layoutSubviews()
        border.path = UIBezierPath(roundedRect: bounds, cornerRadius: 18).cgPath
    }
}
