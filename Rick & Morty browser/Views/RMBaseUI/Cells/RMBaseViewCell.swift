//
//  RMBaseViewCell.swift
//  Rick & Morty browser
//
//  Created by Анатолий Чириков on 06.10.2025.
//

import UIKit
import SnapKit

class RMBaseViewCell: UICollectionViewCell {
    // MARK: - UI

    // Контейнер с градиентной «портальной» рамкой
     let card = UIView()
     let gradient = CAGradientLayer()
     let inner = UIView() // внутренний контейнер под контент

     let imageView = UIImageView()
     let blurBar = UIVisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialDark))
     let nameLabel = UILabel()
     let portalDot = UIView()

    // Скелет‑шиммер
     let shimmer = CAGradientLayer()
    
    // MARK: - Init
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    // MARK: - Lifecycle
    override func layoutSubviews() {
        super.layoutSubviews()
        gradient.frame = card.bounds
        shimmer.frame = imageView.bounds
        shimmer.cornerRadius = inner.layer.cornerRadius
        contentView.layer.shadowPath = UIBezierPath(roundedRect: contentView.bounds, cornerRadius: 16).cgPath
    }
    
    // MARK: - UI setup
     func setupUI() {
        backgroundColor = .clear
        contentView.backgroundColor = .clear

        // Тень карточки
        contentView.layer.shadowColor = RMTheme.portal2.cgColor
        contentView.layer.shadowOpacity = 0.28
        contentView.layer.shadowRadius = 12
        contentView.layer.shadowOffset = CGSize(width: 0, height: 6)

        // Внешняя часть с неоновой рамкой
        contentView.addSubview(card)
        card.layer.cornerRadius = 16
        card.layer.masksToBounds = true
        card.snp.makeConstraints { $0.edges.equalToSuperview() }

        gradient.colors = [RMTheme.portal1.cgColor, RMTheme.portal2.cgColor, RMTheme.portal3.cgColor]
        gradient.startPoint = CGPoint(x: 0.0, y: 0.0)
        gradient.endPoint   = CGPoint(x: 1.0, y: 1.0)
        card.layer.insertSublayer(gradient, at: 0)

        // Внутренний контейнер (через inset делаем «бордер»)
        card.addSubview(inner)
        inner.backgroundColor = UIColor.black.withAlphaComponent(0.25)
        inner.layer.cornerRadius = 14
        inner.layer.masksToBounds = true
        inner.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(2) // видно градиент по краям
        }

        // Картинка
        inner.addSubview(imageView)
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.snp.makeConstraints { $0.edges.equalToSuperview() }

        // Стеклянная подпись
        inner.addSubview(blurBar)
        blurBar.snp.makeConstraints { make in
            make.leading.trailing.bottom.equalToSuperview()
            make.height.equalTo(44)
        }

        nameLabel.font = .systemFont(ofSize: 16, weight: .bold)
        nameLabel.textColor = .white
        nameLabel.numberOfLines = 1
        blurBar.contentView.addSubview(nameLabel)
        nameLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().inset(12)
            make.trailing.equalToSuperview().inset(12)
            make.centerY.equalToSuperview()
        }

        // Маленькая «портальная» точка-акцент
        inner.addSubview(portalDot)
        portalDot.backgroundColor = RMTheme.acidYellow
        portalDot.layer.cornerRadius = 5
        portalDot.layer.shadowColor = RMTheme.portal2.cgColor
        portalDot.layer.shadowRadius = 6
        portalDot.layer.shadowOpacity = 0.7
        portalDot.layer.shadowOffset = .zero
        portalDot.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(8)
            make.leading.equalToSuperview().inset(8)
            make.width.height.equalTo(10)
        }

        // Shimmer
        shimmer.colors = [
            UIColor.white.withAlphaComponent(0.12).cgColor,
            UIColor.white.withAlphaComponent(0.30).cgColor,
            UIColor.white.withAlphaComponent(0.12).cgColor
        ]
        shimmer.startPoint = CGPoint(x: -1, y: 0.5)
        shimmer.endPoint   = CGPoint(x: 2,  y: 0.5)
        shimmer.locations = [0, 0.5, 1]
        shimmer.isHidden = true
        imageView.layer.addSublayer(shimmer)
    }

    // MARK: - Highlight animation
    override var isHighlighted: Bool {
        didSet {
            let scale: CGFloat = isHighlighted ? 0.97 : 1
            UIView.animate(withDuration: 0.12) {
                self.contentView.transform = CGAffineTransform(scaleX: scale, y: scale)
                self.contentView.layer.shadowOpacity = self.isHighlighted ? 0.18 : 0.28
            }
        }
    }

    // MARK: - Shimmer helpers
     func startShimmer() {
        shimmer.isHidden = false
        let anim = CABasicAnimation(keyPath: "locations")
        anim.fromValue = [-1, -0.5, 0]
        anim.toValue   = [1, 1.5, 2]
        anim.duration = 1.2
        anim.repeatCount = .infinity
        shimmer.add(anim, forKey: "shimmer")
    }

     func stopShimmer() {
        shimmer.isHidden = true
        shimmer.removeAllAnimations()
    }
}
