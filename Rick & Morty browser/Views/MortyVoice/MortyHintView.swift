//
//  MortyHintView.swift
//  Rick & Morty browser
//
//  Created by Анатолий Чириков on 02.10.2025.
//

import UIKit
import SnapKit

final class MortyHintView: UIView {
    private let blur = UIVisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialDark))
    private let label = UILabel()
    private let tail = CAShapeLayer()
    
    //MARK: - init
    override init(frame: CGRect) {
        super.init(frame: frame)
        layer.cornerRadius = 14
        layer.masksToBounds = true
        addSubview(blur)
        blur.snp.makeConstraints { $0.edges.equalToSuperview()}
        
        label.textColor = .white
        label.font = .systemFont(ofSize: 14, weight: .semibold)
        label.numberOfLines = 0
        blur.contentView.addSubview(label)
        label.snp.makeConstraints { $0.edges.equalToSuperview().inset(12)}
        
        //хвостик
        tail.fillColor = UIColor.black.withAlphaComponent(0.2).cgColor
        layer.addSublayer(tail)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        //маленький треугольник снизу по центру
        
        let w: CGFloat = 14, h: CGFloat = 8
        let path = UIBezierPath()
        path.move(to: CGPoint(x: bounds.midX - w/2, y: bounds.maxY))
        path.addLine(to: CGPoint(x: bounds.midX, y: bounds.maxY + h))
        path.addLine(to: CGPoint(x: bounds.midX + w/2, y: bounds.maxY))
        path.close()
        tail.path = path.cgPath
        tail.frame = bounds
    }
    func show(over container: UIView,
              anchoredTo anchor: UIView,
              text: String,
              autoDismiss: TimeInterval = 2.0) {
        label.text = text
        if superview == nil { container.addSubview(self)}
        
        //позиционируем над кнопкой
        self.snp.makeConstraints { make in
            make.bottom.equalTo(anchor.snp.top).offset(-10)
            make.centerX.equalTo(anchor.snp.centerX)
            make.width.lessThanOrEqualTo(container.snp.width).multipliedBy(0.8)
            make.leading.greaterThanOrEqualTo(container.snp.leading).dividedBy(1.05)
        }
        container.layoutIfNeeded()
        
        alpha = 0
        transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
        UIView.animate(withDuration: 0.18, delay: 0, options: [.curveEaseOut]) {
            self.alpha = 1
            self.transform = .identity
        }
        
        if autoDismiss > 0 {
            DispatchQueue.main.asyncAfter(deadline: .now() + autoDismiss) { [weak self] in self?.dismiss()}
        }
    }
    
    func dismiss() {
        UIView.animate(withDuration: 0.15, animations: {
            self.alpha = 0
            self.transform = CGAffineTransform(scaleX: 0.97, y: 0.97)
        }) { _ in
            self.removeFromSuperview()
            self.alpha = 1
            self.transform = .identity
        }
    }
}
