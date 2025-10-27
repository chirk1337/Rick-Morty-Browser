//
//  FavoriteStoring.swift
//  Rick & Morty browser
//
//  Created by Анатолий Чириков on 02.10.2025.
//

import Foundation
import CoreData

protocol FavoriteStoring {
    func isFavorite(id: Int) -> Bool
    func addFavorite(_ item: DetailRMViewModel)
    func removeFavorite(id: Int)
    func allFavorites() -> [DetailRMViewModel]
    func fetchResultController() -> NSFetchedResultsController<FavoriteCharacter>
}

enum FavoriteEvent {
    case added(id: Int), remove(id: Int)
}

extension Notification.Name {
    static let favoriteChanged = Notification.Name("favoriteChanged")
}

final class CoreDataFavoriteStore: FavoriteStoring {
    static let shared = CoreDataFavoriteStore(stack: .shared)
    private let stack: CoreDataStack
    
    init(stack: CoreDataStack) { self.stack = stack}
    
    func isFavorite(id: Int) -> Bool {
        let req: NSFetchRequest<FavoriteCharacter> = FavoriteCharacter.fetchRequest()
        req.predicate = NSPredicate(format: "id == %d", id)
        req.fetchLimit = 1
        do {
            let count = try stack.viewContext.count(for: req as! NSFetchRequest<NSFetchRequestResult>)
            return count > 0
        } catch {
            print("isFavorite count error: \(error)")
            return false
        }
    }
    
    func addFavorite(_ item: DetailRMViewModel) {
        let id64 = Int64(item.id)
        stack.performBackgroundTask { ctx in
            let req: NSFetchRequest<FavoriteCharacter> = FavoriteCharacter.fetchRequest()
            req.predicate = NSPredicate(format: "id == %d", id64)
            req.fetchLimit = 1
            
            let obj: FavoriteCharacter
            if let existing = try? ctx.fetch(req).first {
                obj = existing
            } else {
                obj = FavoriteCharacter(context: ctx)
                obj.id = id64
            }
            
            obj.id = id64
            obj.name = item.name
            obj.status = item.status
            obj.species = item.species
            obj.gender = item.gender
            obj.imageURL = item.image.absoluteString
            obj.episodesIDs = item.episodesIDs
            //obj.createdAt = obj.createdAt == .distantPast ? Date() : obj.createdAt
            
            do {
                try ctx.obtainPermanentIDs(for: [obj])
                print("[CD] BG save store path:", ctx.cd_storeURLPath, "id:", item.id)

                try ctx.save()
                DispatchQueue.main.async {
                    NotificationCenter.default.post(name: .favoriteChanged,
                                                    object: nil,
                                                    userInfo: ["event": FavoriteEvent.added(id: item.id)])
                    print("save success")
                }
            } catch {
                print("CD Save Error: \(error)")
            }
        }
    }
    
    func removeFavorite(id: Int) {
        let id64 = Int64(id)
        stack.performBackgroundTask { ctx in
            let req: NSFetchRequest<FavoriteCharacter> = FavoriteCharacter.fetchRequest()
            req.predicate = NSPredicate(format: "id == %d", id64)
            if let objects = try? ctx.fetch(req) {
                for o in objects { ctx.delete(o) }
                    try? ctx.save()
                    DispatchQueue.main.async {
                        NotificationCenter.default.post(name: .favoriteChanged,
                                                        object: nil,
                                                        userInfo: ["event": FavoriteEvent.remove(id: id)])
                    }
                
            }
        }
    }
    
    func allFavorites() -> [DetailRMViewModel] {
        let req: NSFetchRequest<FavoriteCharacter> = FavoriteCharacter.fetchRequest()
        req.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
        let items = (try? stack.viewContext.fetch(req))
        return items?.compactMap { $0.asDetailVM} ?? []
    }
    
    func fetchResultController() -> NSFetchedResultsController<FavoriteCharacter> {
        let req: NSFetchRequest<FavoriteCharacter> = FavoriteCharacter.fetchRequest()
        req.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
        return NSFetchedResultsController(fetchRequest: req,
                                          managedObjectContext: stack.viewContext,
                                          sectionNameKeyPath: nil,
                                          cacheName: nil)
    }
}

//MARK: - Mapping
private extension FavoriteCharacter {
    var asDetailVM: DetailRMViewModel? {
        guard let url = URL(string: imageURL) else { return nil}
        return DetailRMViewModel(id: Int(id),
                                 name: name,
                                 status: status ?? "unknown",
                                 species: species ?? "",
                                 gender: gender ?? "",
                                 image: url,
                                 episodesIDs: [])
    }
}
