//___FILEHEADER___

import XCTest
@testable import Rick___Morty_browser
import CoreData

final class FavoritesStoreTests: XCTestCase {
    
    private var stack: CoreDataStack!
    private var store: CoreDataFavoriteStore!

    override func setUpWithError() throws {
        try super.setUpWithError()
        
        stack = CoreDataStack(modelName: "RMDataModel")
        store = CoreDataFavoriteStore(stack: stack)
        
        try purgeFavorite()
    }

    override func tearDownWithError() throws {
        try purgeFavorite()
        stack = nil
        store = nil
        try super.tearDownWithError()
    }
//MARK: - Tests
    
    func test_CoreDataStack_LoadStore() {
        let path = stack.viewContext.cd_storeURLPath
        XCTAssert(path.isEmpty)
        print("[TEST] store path:",path)
    }
    
    func test_AddFavorite_InsertOneObject() throws {
        let vm = makeVM(id: 101)
        let exp = expectation(description: "favorite added")
        let token = NotificationCenter.default.addObserver(forName: .favoriteChanged,
                                                           object: nil,
                                                           queue: .main) { _ in
            exp.fulfill()
        }
        store.addFavorite(vm)
        wait(for: [exp], timeout: 2.0)
        NotificationCenter.default.removeObserver(token)
        
        let all = try fetchAll()
        XCTAssertEqual(all.count, 1)
        XCTAssertEqual(all.first?.id, 101)
        XCTAssertEqual(all.first?.name, "Rick")
        XCTAssertNotNil(all.first?.createdAt)
    }

    func test_AddFavorite_Twice_IsIdempotenr() throws {
        let vm = makeVM(id: 777)
        let exp1 = expectation(description: "added first")
        let exp2 = expectation(description: "added second")
        
        observeOnce(.favoriteChanged, fulfill: exp1)
        store.addFavorite(vm)
        wait(for: [exp1], timeout: 2.0)
        
        observeOnce(.favoriteChanged, fulfill: exp2)
        store.addFavorite(vm)
        wait(for: [exp2], timeout: 2.0)
        
        let all = try fetchAll()
        XCTAssertEqual(all.count, 1)
        XCTAssertEqual(all.first?.id, 777)
    }
    
    func test_RemoveFavorite_DeletsObjects() throws {
        let vm = makeVM(id: 42)
        observeOnce(.favoriteChanged) { _ in }.waitAndIgnore(timeOut: 2) {
            self.store.addFavorite(vm)
        }
        
        let exp = expectation(description: "removed")
        observeOnce(.favoriteChanged,fulfill: exp)
        store.removeFavorite(id: 42)
        wait(for: [exp], timeout: 2.0)
        
        let all = try fetchAll()
        XCTAssertEqual(all.count, 0)
    }
    
    func test_IsFavorite_ReflectsState() throws {
        let vm = makeVM(id: 5)
        
        XCTAssertFalse(store.isFavorite(id: 5))
        
        observeOnce(.favoriteChanged) { _ in}.waitAndIgnore(timeOut: 2) {
            self.store.addFavorite(vm)
        }
        XCTAssertTrue(store.isFavorite(id: 5))
        
        observeOnce(.favoriteChanged) {_ in }.waitAndIgnore(timeOut: 2) {
            self.store.removeFavorite(id: 5)
        }
        XCTAssertFalse(store.isFavorite(id: 5))
    }
    
    func test_FRC_NotificationInsert() throws {
        // Настраиваем FRC поверх viewContext
        let req: NSFetchRequest<FavoriteCharacter> = FavoriteCharacter.fetchRequest()
        req.sortDescriptors = [NSSortDescriptor(key: "creadAt", ascending: false)]
        let frc = NSFetchedResultsController(fetchRequest: req,
                                             managedObjectContext: stack.viewContext,
                                             sectionNameKeyPath: nil,
                                             cacheName: nil)
        
        class Delegate: NSObject, NSFetchedResultsControllerDelegate {
            var changed: XCTestExpectation?
            func controllerDidChangeContent(_ controller: NSFetchedResultsController<any NSFetchRequestResult>) {
                changed?.fulfill()
            }
        }
        let delegate = Delegate()
        let changed = expectation(description: "frc changed on insert")
        delegate.changed = changed
        frc.delegate = delegate
        try frc.performFetch()
        
        observeOnce(.favoriteChanged) { _ in }.waitAndIgnore(timeOut: 2) {
            self.store.addFavorite(self.makeVM(id: 909))
        }
        wait(for: [changed], timeout: 2.0)
        
        // Проверка коллекции FRC
        XCTAssertEqual(frc.fetchedObjects?.count ?? 0, 1)
        XCTAssertEqual((frc.fetchedObjects?.first as? FavoriteCharacter)?.id, 909)
    }
    
    func test_allFavorites_ReturnViewModels() throws {
        observeOnce(.favoriteChanged) { _ in }.waitAndIgnore(timeOut: 2) {
            self.store.addFavorite(self.makeVM(id: 1, name: "Morty"))
        }
        // Чуть подождём, чтобы createdAt отличался
        usleep(50_000)
        observeOnce(.favoriteChanged) { _ in }.waitAndIgnore(timeOut: 2) {
            self.store.addFavorite(self.makeVM(id: 2, name: "Rick"))
        }
        
        let vms = store.allFavorites()
        XCTAssertEqual(vms.count, 2)
        // Сортировка по createdAt desc — второй добавленный идёт первым
        XCTAssertEqual(vms.first?.id, 2)
        XCTAssertEqual(vms.last?.id, 1)
    }
    //MARK: - Helpers
    private func makeVM(id: Int, name: String = "Rick") -> DetailRMViewModel {
        return DetailRMViewModel(id: id,
                                 name: name,
                                 status: "Alive",
                                 species: "Human",
                                 gender: "Male",
                                 image: URL(string: "https://rickandmortyapi.com/api/character/avatar/\(id).jpeg")!,
                                 episodesIDs: [])
    }
    
    private func fetchAll() throws -> [FavoriteCharacter] {
        let req: NSFetchRequest<FavoriteCharacter> = FavoriteCharacter.fetchRequest()
        req.sortDescriptors = [NSSortDescriptor(key: "creadAt", ascending: false)]
        return try stack.viewContext.fetch(req)
    }
    
    private func purgeFavorite() throws {
        let ctx = stack.viewContext
        let fetch: NSFetchRequest<NSFetchRequestResult> = NSFetchRequest(entityName: "FavoriteCharacter")
        let delete = NSBatchDeleteRequest(fetchRequest: fetch)
        delete.resultType = .resultTypeObjectIDs
        let result = try ctx.execute(delete) as? NSBatchDeleteResult
        if let ids = result?.result as? [NSManagedObjectID], !ids.isEmpty {
            let changes = [NSDeletedObjectsKey: ids]
            NSManagedObjectContext.mergeChanges(fromRemoteContextSave: changes, into: [ctx])
        }
        try ctx.save()
    }
    // — упрощённый подписчик на одноразовую нотификацию .favoriteChanged
    @discardableResult
    private func observeOnce(_ name: Notification.Name,
                             fulfill exp: XCTestExpectation? = nil,
                             handler: ((Notification) -> Void)? = nil) -> NSObjectProtocol {
        let token = NotificationCenter.default.addObserver(forName: name, object: nil, queue: .main) { note in
        handler?(note)
            exp?.fulfill()
            NotificationCenter.default.removeObserver(self, name: name, object: nil)
        }
        return token
    }
}
// Небольшой сахар, чтобы «подождать действие и проигнорировать результат»
private extension NSObjectProtocol {
    func waitAndIgnore(timeOut: TimeInterval, do work: () -> Void) {
        let exp = XCTestExpectation(description: "tmp wait")
        let deadline = DispatchTime.now() + timeOut
        let queue = DispatchQueue.main
        var fulFilled = false
        var token = NotificationCenter.default.addObserver(forName: .favoriteChanged,
                                                           object: nil,
                                                           queue: .main) { _ in
        if !fulFilled {
                fulFilled = true
            exp.fulfill()
            }
        }
          work()
        let _ = XCTWaiter.wait(for: [exp], timeout: timeOut)
        NotificationCenter.default.removeObserver(token)
    }
}
