//
//  FavoriteCollectionViewCell.swift
//  Rick & Morty browser
//
//  Created by Анатолий Чириков on 03.10.2025.
//

import UIKit
import SnapKit
import Nuke

final class FavoriteCollectionViewCell: RMBaseViewCell {
    //MARK: - Properties
    private var imageTask: ImageTask?
    private let removeButton = UIButton(type: .system)
    
    var onRemove: (() -> Void)?
    
    //MARK: -Life
    override func prepareForReuse() {
        super.prepareForReuse()
        imageTask?.cancel()
        imageView.image = nil
        imageView.image = nil
        stopShimmer()
    }
    
    //MARK: - Methods
    func configure(name: String, imageURL: URL?) {
        nameLabel.text = name
        
        if let url = imageURL {
            let req = ImageRequest(url: url)
            imageTask = ImagePipeline.shared.loadImage(with: req) { [weak self] result in
                switch result {
                case .success(let r): self?.imageView.image = r.image
                case .failure: self?.imageView.image = UIImage(systemName: "person.crop.square")
                }
            }
        } else {
            imageView.image = UIImage(systemName: "person.crop.square")
        }
    }
    //MARK: - override
    override func setupUI() {
        super.setupUI()
        //remove button сердчеко со знаком -
        removeButton.setImage(UIImage(systemName: "heart.slash"), for: .normal)
        removeButton.tintColor = .white
        blurBar.contentView.addSubview(removeButton)
        removeButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().inset(8)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(28)
        }
        removeButton.addTarget(self, action: #selector(removeTapped), for: .touchUpInside)
            }
    
    @objc private func removeTapped() {
        let h = UIImpactFeedbackGenerator(style: .light); h.impactOccurred()
        onRemove?()
    }
}


