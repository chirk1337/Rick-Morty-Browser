//
//  GeneralViewController.swift
//  Rick & Morty Browser
//
//  Created by Анатолий Чириков on 22.09.2025.
//

import UIKit
import SnapKit

class GeneralViewController: UIViewController {
    
    //MARK: - Properies
    private var viewModel: ViewModelRMProtocol
    private var items: [GeneralRMViewModel] = []
    
    //MARK: - GUI variables
    
    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        let width = (view.frame.width - 15) / 2
        
        layout.itemSize = CGSize(width: width, height: width)
        layout.minimumLineSpacing = 5
        layout.minimumInteritemSpacing = 5
        
        let collection = UICollectionView(frame: CGRect(x: 0,
                                                        y: 0,
                                                        width: view.frame.width,
                                                        height: view.frame.height), collectionViewLayout: layout)
        collection.delegate = self
        collection.dataSource = self
        collection.alwaysBounceVertical = true
        
        return collection
        
    }()
    
    //MARK: - Initializators
    
    init(viewModel: ViewModelRMProtocol) {
        self.viewModel = viewModel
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
        configureRefreshControl()
        configureBar()
        
        viewModel.viewDidLoad()
    }
    
    //MARK: - Private Methods
    
    private func setupViewModel() {
        viewModel.onItems = { [weak self] items in
            self?.items = items
            self?.collectionView.reloadData()
        }
        viewModel.onLoading = { [weak self] isLoading in
            
        }
        viewModel.onError = { [weak self] error in
            
        }
        viewModel.onShowDetail = { [weak self] detailVM in
            let vc = DetailViewController(detailItems: detailVM)
            self?.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    private func setupUI() {
        view.addSubview(collectionView)
        
        
        collectionView.register(GeneralCollectionViewCell.self,
                                forCellWithReuseIdentifier: "GeneralCollectionViewCell")
        
        setupConstraints()
    }
    
    private func setupConstraints() {
        collectionView.snp.makeConstraints { make in
            make.top.equalToSuperview().inset(15)
            make.leading.trailing.equalToSuperview().inset(5)
            make.bottom.equalToSuperview()
        }
    }
    
    private func configureRefreshControl() {
        collectionView.refreshControl = UIRefreshControl()
        
        collectionView.refreshControl?.addTarget(self,
                                                 action: #selector(refreshData),
                                                 for: .valueChanged)
        
    }
    
    @objc private func refreshData() {
        collectionView.reloadData()
        
        DispatchQueue.main.async {
            self.collectionView.refreshControl?.endRefreshing()
        }
    }
    
    private func configureBar() {
        navigationItem.title = "Rick & Morty Browser"
        navigationItem.hidesSearchBarWhenScrolling = false
        
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.titleTextAttributes = [.foregroundColor: UIColor.white]
        
        
    }
    

}
//MARK: - UICollectionViewDataSource

extension GeneralViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        viewModel.numberOfItems()
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "GeneralCollectionViewCell",
                                                            for: indexPath) as? GeneralCollectionViewCell else {
            return UICollectionViewCell()
        }
        
        let character = viewModel.item(at: indexPath.item)
        cell.configure(character: character)
        
        return cell
    }
    
    
}
// MARK: - UICollectionViewDelegate
extension GeneralViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        viewModel.didSelectItem(at: indexPath.item)
    }
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let visible = collectionView.indexPathsForVisibleItems.map(\.item).max() ?? 0
        viewModel.loadNextPageIfNeeded(currentIndex: visible)
    }
}
