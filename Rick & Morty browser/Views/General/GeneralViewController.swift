//
//  GeneralViewController.swift
//  Rick & Morty Browser
//
//  Created by Анатолий Чириков on 22.09.2025.
//

import UIKit
import SnapKit
import Nuke

final class GeneralViewController: RMBaseViewController {

    // MARK: - Properties
    private var viewModel: ViewModelRMProtocol
    private var items: [GeneralRMViewModel] = []
    private let preheater = ImagePrefetcher()

    

    // MARK: - UI
    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumLineSpacing = 12
        layout.minimumInteritemSpacing = 10
        layout.sectionInset = UIEdgeInsets(top: 12, left: 12, bottom: 12, right: 12)

        let collection = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collection.delegate = self
        collection.dataSource = self
        collection.alwaysBounceVertical = true
        collection.showsVerticalScrollIndicator = false
        collection.backgroundColor = .clear
        return collection
    }()

    private let spinner: UIActivityIndicatorView = {
        let s = UIActivityIndicatorView(style: .large)
        s.hidesWhenStopped = true
        s.color = .white
        return s
    }()

    // MARK: - Init
    init(viewModel: ViewModelRMProtocol) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        collectionView.prefetchDataSource = self

        setupUI()
        configureRefreshControl()
        configureBar()

        setupViewModel()
        viewModel.viewDidLoad()
    }

    

    // MARK: - ViewModel bindings
    private func setupViewModel() {
        viewModel.onItems = { [weak self] items in
            guard let self else { return }
            self.items = items
            self.collectionView.reloadData()
            self.collectionView.refreshControl?.endRefreshing()
        }
        viewModel.onLoading = { [weak self] isLoading in
            guard let self else { return }
            DispatchQueue.main.async {
                isLoading ? self.spinner.startAnimating() : self.spinner.stopAnimating()
                self.view.isUserInteractionEnabled = !isLoading
            }
        }
        viewModel.onError = { [weak self] error in
            guard let self else { return }
            self.showAlertError(message: error, retryTitle: L10n.retry) {
                self.viewModel.viewDidLoad()
            }
        }
        viewModel.onShowDetail = { [weak self] vm in
            guard let self else { return }
            let vc = DetailViewController(detailItems: vm)
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }

    // MARK: - UI setup
    private func setupUI() {
        view.addSubview(collectionView)
        view.addSubview(spinner)

        collectionView.register(GeneralCollectionViewCell.self,
                                forCellWithReuseIdentifier: "GeneralCollectionViewCell")

        collectionView.snp.makeConstraints { make in
            make.edges.equalTo(view.safeAreaLayoutGuide)
        }
        spinner.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
    }

    

    private func configureRefreshControl() {
        let rc = UIRefreshControl()
        rc.addTarget(self, action: #selector(refreshData), for: .valueChanged)
        collectionView.refreshControl = rc
    }

    @objc private func refreshData() {
        viewModel.reload()
    }

    private func configureBar() {
        title = L10n.appTitle
        navigationController?.navigationBar.prefersLargeTitles = true

        
        
        let fav = UIBarButtonItem(image: UIImage(systemName: "heart.text.square.fill"),
                                  style: .plain, target: self, action: #selector(openFavorites))
        navigationItem.rightBarButtonItem = fav
    }
    
    @objc private func openFavorites() {
        let vc = FavoritesViewController(store: CoreDataFavoriteStore.shared)
        navigationController?.pushViewController(vc, animated: true)
    }

    // MARK: - Alerts
    private func showAlertError(title: String = "Ошибка",
                                message: String,
                                retryTitle: String? = nil,
                                onRetry: (() -> Void)? = nil) {
        DispatchQueue.main.async {
            if let presented = self.presentedViewController as? UIAlertController,
               presented.title == title, presented.message == message {
                return
            }
            let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "ОК", style: .cancel))
            if let retryTitle, let onRetry {
                alert.addAction(UIAlertAction(title: retryTitle, style: .destructive) { _ in onRetry() })
            }
            self.present(alert, animated: true)
        }
    }
}

// MARK: - DataSource
extension GeneralViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        print("count \(items.count)")
        return viewModel.numberOfItems()
    }

    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: "GeneralCollectionViewCell", for: indexPath
        ) as? GeneralCollectionViewCell else {
            return UICollectionViewCell()
        }
        let character = viewModel.item(at: indexPath.item)
        cell.configure(character: character)
        return cell
    }
}

// MARK: - Delegate
extension GeneralViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        viewModel.didSelectItem(at: indexPath.item)
    }
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let visible = collectionView.indexPathsForVisibleItems.map(\.item).max() ?? 0
        viewModel.loadNextPageIfNeeded(currentIndex: visible)
    }
}

// MARK: - Flow layout sizing
extension GeneralViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {
        // 2 колонки
        let layout = collectionViewLayout as! UICollectionViewFlowLayout
        let insets = layout.sectionInset.left + layout.sectionInset.right
        let spacing = layout.minimumInteritemSpacing
        let width = (collectionView.bounds.width - insets - spacing) / 2
        // Соотношение 4:5 для симпатичной карточки
        return CGSize(width: floor(width), height: floor(width * 1.25))
    }
}

//MARK: - UICollectionViewDataSourcePrefetching
extension GeneralViewController: UICollectionViewDataSourcePrefetching {
    func collectionView(_ collectionView: UICollectionView, prefetchItemsAt indexPaths: [IndexPath]) {
        let urls = indexPaths.compactMap { viewModel.item(at: $0.item).image}
        preheater.startPrefetching(with: urls)
        
        if let max = indexPaths.map(\.item).max() {
            viewModel.loadNextPageIfNeeded(currentIndex: max)
        }
    }
    func collectionView(_ collectionView: UICollectionView, cancelPrefetchingForItemsAt indexPaths: [IndexPath]) {
        let urls = indexPaths.compactMap { viewModel.item(at: $0.item).image}
        preheater.stopPrefetching(with: urls)
    }
    
    
}
