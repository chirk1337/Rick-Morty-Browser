//
//  FavoritesViewController.swift
//  Rick & Morty browser
//
//  Created by Анатолий Чириков on 03.10.2025.
//

import UIKit
import SnapKit
import Nuke
import CoreData

final class FavoritesViewController: RMBaseViewController {
    
    private let store: FavoriteStoring
    private var frc: NSFetchedResultsController<FavoriteCharacter>!
    
    //UI
    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumLineSpacing = 12
        layout.minimumInteritemSpacing = 10
        layout.sectionInset = UIEdgeInsets(top: 12, left: 12, bottom: 12, right: 12)
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = .clear
        cv.alwaysBounceVertical = true
        cv.showsVerticalScrollIndicator = false
        cv.delegate = self
        cv.dataSource = self
        cv.register(FavoriteCollectionViewCell.self, forCellWithReuseIdentifier: "FavoriteCell")
        return cv
    }()
    
    private var items: [FavoriteCharacter] = []
    
    init(store: FavoriteStoring) {
        self.store = store
        super.init(nibName: nil, bundle: nil)
    }
    
    @MainActor required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = L10n.favoritesTitle
        
        view.addSubview(collectionView)
        collectionView.snp.makeConstraints { $0.edges.equalTo(view.safeAreaLayoutGuide) }
        setupFC()

        NotificationCenter.default.addObserver(self,
                                               selector: #selector(reloadFromNotification),
                                               name: .favoriteChanged,
                                               object: nil)
        
        NotificationCenter.default.addObserver(self,
                selector: #selector(ctxChanged(_:)),
                name: .NSManagedObjectContextObjectsDidChange,
                object: CoreDataStack.shared.viewContext)
    }
    @objc private func ctxChanged(_ note: Notification) {
        print("[CD] viewContext did change:", note.userInfo?[NSInsertedObjectsKey] ?? [])
    }
    private func setupFC() {
        frc = store.fetchResultController()
        frc.delegate = self
        do {
            try frc.performFetch()
            items = frc.fetchedObjects ?? []
            print("[CD] viewContext store path:", CoreDataStack.shared.viewContext.cd_storeURLPath)
            print("[CD] Favorites initial count:", items.count)
            collectionView.reloadData()
            
            let req: NSFetchRequest<FavoriteCharacter> = FavoriteCharacter.fetchRequest()
            let all = try CoreDataStack.shared.viewContext.fetch(req)
        } catch {
            print("FRC fetch error: \(error)")
        }
    }
    
    @objc private func reloadFromNotification() {
        do {
            try frc.performFetch()
            items = frc.fetchedObjects ?? []
            collectionView.reloadData()
        } catch {
            print("FRC refetch error: \(error)")
        }
    }
}

extension FavoritesViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        print("favorite count\(items.count)")
        return items.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "FavoriteCell",
                                                            for: indexPath) as? FavoriteCollectionViewCell else {
            return UICollectionViewCell()
        }
        let obj = items[indexPath.item]
        let url = URL(string: obj.imageURL)
        cell.configure(name: obj.name, imageURL: url)
        cell.onRemove = { [weak self] in
            self?.store.removeFavorite(id: Int(obj.id))
        }
        return cell
    }
}
 
extension FavoritesViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let obj = items[indexPath.item]
        guard let url = URL(string: obj.imageURL) else { return }
        let vm = DetailRMViewModel(id: Int(obj.id),
                                   name: obj.name,
                                   status: obj.status ?? "unknown",
                                   species: obj.species ?? "",
                                   gender: obj.gender ?? "",
                                   image: url,
                                   episodesIDs: obj.episodesIDs ?? [])
        let vc = DetailViewController(detailItems: vm)
        navigationController?.pushViewController(vc, animated: true)
    }
}
extension FavoritesViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let layout = collectionViewLayout as! UICollectionViewFlowLayout
        let insets = layout.sectionInset.left + layout.sectionInset.right
        let spacing = layout.minimumInteritemSpacing
        let width = (collectionView.bounds.width - insets - spacing) / 2
        return CGSize(width: floor(width), height: floor(width * 1.25))
    }
}

extension FavoritesViewController: NSFetchedResultsControllerDelegate {
    func controllerDidChangeContent(_ controller: NSFetchedResultsController<any NSFetchRequestResult>) {
        items = frc.fetchedObjects ?? []
        print("[CD] Favorites updated count:", items.count)

        collectionView.reloadData()
        let req: NSFetchRequest<FavoriteCharacter> = FavoriteCharacter.fetchRequest()
        req.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
        do {
            let all = try CoreDataStack.shared.viewContext.fetch(req)
            print("[CD] Direct fetch count:", all.count)
        } catch {
            print("Direct fetch error:", error)
        }

    }
}
