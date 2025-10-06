//
//  StatusPillView.swift
//  Rick & Morty browser
//
//  Created by Анатолий Чириков on 06.10.2025.
//

import UIKit
import SnapKit

final class StatusPillView: UIView {
    private let iconView = UIImageView()
    private let label = UILabel()
    private let border = CAShapeLayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = UIColor.clear

        let blur = UIVisualEffectView(effect: UIBlurEffect(style: .systemThinMaterialDark))
        blur.isUserInteractionEnabled = false
        blur.layer.cornerRadius = 16
        blur.layer.masksToBounds = true
        addSubview(blur)
        blur.snp.makeConstraints { $0.edges.equalToSuperview() }

        layer.cornerRadius = 16
        layer.masksToBounds = false

        addSubview(iconView)
        addSubview(label)

        iconView.contentMode = .scaleAspectFit
        iconView.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 12, weight: .bold)

        label.font = .systemFont(ofSize: 12, weight: .bold)

        iconView.snp.makeConstraints { make in
            make.leading.equalToSuperview().inset(12)
            make.centerY.equalToSuperview()
            make.size.equalTo(CGSize(width: 14, height: 14))
        }
        label.snp.makeConstraints { make in
            make.leading.equalTo(iconView.snp.trailing).offset(6)
            make.trailing.equalToSuperview().inset(12)
            make.centerY.equalToSuperview()
        }

        border.fillColor = UIColor.clear.cgColor
        border.lineWidth = 1
        layer.addSublayer(border)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func layoutSubviews() {
        super.layoutSubviews()
        border.path = UIBezierPath(roundedRect: bounds, cornerRadius: 16).cgPath
    }

    func apply(status: String) {
        let color = RMTheme.statusColor(for: status)
        label.text = status
        label.textColor = color
        let iconName: String = {
            switch status.lowercased() {
            case "alive": return "heart.fill"
            case "dead":  return "xmark.octagon.fill"
            default:      return "questionmark.circle.fill"
            }
        }()
        iconView.tintColor = color
        iconView.image = UIImage(systemName: iconName)
        backgroundColor = color.withAlphaComponent(0.18)
        border.strokeColor = color.withAlphaComponent(0.7).cgColor
        layer.shadowColor = color.cgColor
        layer.shadowOpacity = 0.35
        layer.shadowRadius = 10
        layer.shadowOffset = CGSize(width: 0, height: 4)
    }
}
