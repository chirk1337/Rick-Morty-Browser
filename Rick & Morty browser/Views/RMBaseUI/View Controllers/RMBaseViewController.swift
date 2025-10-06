//
//  RMBaseViewController.swift
//  Rick & Morty browser
//
//  Created by Анатолий Чириков on 03.10.2025.
//

import UIKit
import SnapKit

class RMBaseViewController: UIViewController {
    let gradientBG = CAGradientLayer()
    let glow1 = UIView(); let glow2 = UIView()

    override func viewDidLoad() {
        super.viewDidLoad()
        installCosmicBackground()
        styleNavigationBar()
    }

    func installCosmicBackground() {
        view.layer.insertSublayer(gradientBG, at: 0)
        gradientBG.colors = [RMTheme.bg1.cgColor, RMTheme.bg2.cgColor]
        gradientBG.startPoint = CGPoint(x: 0.1, y: 0.0)
        gradientBG.endPoint = CGPoint(x: 0.9, y: 1.0)

        glow1.backgroundColor = RMTheme.plasmaPurple.withAlphaComponent(0.18)
        glow2.backgroundColor = RMTheme.portal2.withAlphaComponent(0.14)
        view.addSubview(glow1); view.addSubview(glow2)

        glow1.snp.makeConstraints { make in
            make.width.height.equalTo(420); make.centerX.equalToSuperview().offset(-160)
            make.top.equalTo(view.safeAreaLayoutGuide).offset(-140)
        }
        glow2.snp.makeConstraints { make in
            make.width.height.equalTo(360); make.centerX.equalToSuperview().offset(140)
            make.bottom.equalToSuperview().inset(-140)
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientBG.frame = view.bounds
        glow1.layer.cornerRadius = glow1.bounds.width/2
        glow2.layer.cornerRadius = glow2.bounds.width/2
    }

    func styleNavigationBar() {
        let app = UINavigationBarAppearance()
        app.configureWithOpaqueBackground()
        app.backgroundColor = RMTheme.bg2
        app.titleTextAttributes = [.foregroundColor: UIColor.white]
        app.largeTitleTextAttributes = [.foregroundColor: UIColor.white,
                                        .font: UIFont.systemFont(ofSize: 32, weight: .black)]
        navigationController?.navigationBar.standardAppearance = app
        navigationController?.navigationBar.scrollEdgeAppearance = app
        navigationController?.navigationBar.tintColor = .white
    }
}

