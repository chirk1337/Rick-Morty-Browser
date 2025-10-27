//
//  GeneralCollectionViewCell.swift
//  Rick & Morty Browser
//
//  Created by Анатолий Чириков on 22.09.2025.
//

import UIKit
import SnapKit

final class GeneralCollectionViewCell: UICollectionViewCell {
    //MARK: - GUI Variables
    
    private lazy var imageView: UIImageView = {
        let imageView = UIImageView()
        
        imageView.image = UIImage(named: "Image")
        
        return imageView
    }()
    
    private lazy var blackView: UIView = {
        let view = UIView()
        view.backgroundColor = .black
        view.alpha = 0.5
        return view
    }()
    
    private lazy var nameLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 17, weight: .bold)
        label.textColor = .white
        label.text = "Rick"
        return label
    }()
    
    //MARK: - Initializators
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    //MARK: - Methods
    
    
    
    //MARK: - Private Methods
    
    private func setupUI() {
        addSubview(imageView)
        addSubview(blackView)
        addSubview(nameLabel)
        
        setupConstraints()
    }
    
    private func setupConstraints() {
        imageView.snp.makeConstraints { make in
            make.size.edges.equalToSuperview()
        }
        
        blackView.snp.makeConstraints { make in
            make.height.equalTo(50)
            make.bottom.trailing.leading.equalToSuperview()
        }
        
        nameLabel.snp.makeConstraints { make in
            make.top.leading.equalTo(blackView)
            make.trailing.bottom.equalTo(blackView).offset(5)
        }
    }
}
