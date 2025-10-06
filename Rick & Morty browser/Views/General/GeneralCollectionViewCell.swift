//
//  GeneralCollectionViewCell.swift
//  Rick & Morty Browser
//
//  Created by Анатолий Чириков on 22.09.2025.
//

import UIKit
import SnapKit
import Nuke
import NukeExtensions

final class GeneralCollectionViewCell: UICollectionViewCell {
    
    //MARK: - Properties
    private var imageTask: ImageTask?
    //MARK: - GUI Variables
    
    private lazy var imageView: UIImageView = {
        let imageView = UIImageView()
        
        //imageView.image = UIImage(named: "Image")
        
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
    
    //MARK: - life cycle
    
    override func prepareForReuse() {
        super.prepareForReuse()
        imageTask?.cancel()
        imageTask = nil
        imageView.image = nil
    }
    //MARK: - Methods
    
    func configure(character: GeneralRMViewModel) {
        nameLabel.text = character.name
        
        imageTask?.cancel()
                imageView.image = UIImage(systemName: "person.crop.square")

        let request = ImageRequest(url: character.image)
        imageTask = ImagePipeline.shared.loadImage(with: request) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let response):
                self.imageView.image = response.image
            case .failure:
                self.imageView.image = UIImage(systemName: "xmark.circle")
            }
        }
    }
    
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
