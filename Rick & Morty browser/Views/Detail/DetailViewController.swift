//
//  DetailViewController.swift
//  Rick & Morty Browser
//
//  Created by Анатолий Чириков on 22.09.2025.
//

import UIKit
import SnapKit




final class DetailViewController:UIViewController {
    
    
    //MARK: - Propeties
    //private var viewModel: ViewModelRMProtocol
    private var detailItems: DetailRMViewModel

    //MARK: - GUI Variables
    
    private lazy var imageView:UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.image = UIImage(named: "Image")
        return imageView
    }()
    
    private lazy var nameLabel:UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.font = .systemFont(ofSize: 20, weight: .bold)
        label.text = "Rick Sanchez"
        return label
    }()
    
    private lazy var statusLabel:UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.text = "Alive"
        return label
    }()
    
    private lazy var speciesLabel:UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.text = "Human"
        return label
    }()
    
    private lazy var genderLabel:UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.text = "Male"
        return label
    }()
    
    private lazy var stackView: UIStackView = {
        let stack = UIStackView(arrangedSubviews: [
            imageView,
            nameLabel,
            statusLabel,
            speciesLabel,
            genderLabel
        ])
        
        stack.axis = .vertical
        stack.spacing = 5
        stack.alignment = .center
        stack.distribution = .equalSpacing
        
        
        return stack
    }()
    
    //MARK: - Initializators
    
    init(detailItems: DetailRMViewModel) {
        self.detailItems = detailItems
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    //MARK: - Life cycle
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        
        setupUI()
    }
    
    //MARK: - Private methods
    
    private func setupUI() {
        view.addSubview(stackView)
        
        setupConstrains()
    }
    
    private func setupConstrains() {
        stackView.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide)
            make.leading.trailing.equalToSuperview()
            make.bottom.equalToSuperview().inset(20)
        }
    }
}
