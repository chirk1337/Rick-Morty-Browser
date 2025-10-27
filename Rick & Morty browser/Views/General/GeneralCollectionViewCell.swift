//
//  GeneralCollectionViewCell.swift
//  Rick & Morty Browser
//
//  Created by Анатолий Чириков on 22.09.2025.
//

import UIKit
import SnapKit
import Nuke

final class GeneralCollectionViewCell: RMBaseViewCell {

    // MARK: - Properties
    private var imageTask: ImageTask?

    // MARK: - Lifecycle
    
    override func prepareForReuse() {
        super.prepareForReuse()
        imageTask?.cancel()
        imageTask = nil
        imageView.image = nil
        stopShimmer()
    }

    // MARK: - Configure
    func configure(character: GeneralRMViewModel) {
        nameLabel.text = character.name

        // placeholder + shimmer
        imageView.image = nil
        startShimmer()

        let request = ImageRequest(url: character.image)
        imageTask?.cancel()
        imageTask = ImagePipeline.shared.loadImage(with: request) { [weak self] result in
            guard let self else { return }
            self.stopShimmer()
            switch result {
            case .success(let response):
                self.imageView.image = response.image
            case .failure:
                self.imageView.image = UIImage(systemName: "xmark.circle")
                self.imageView.tintColor = .secondaryLabel
                self.imageView.contentMode = .scaleAspectFit
            }
        }
    }

    
}
