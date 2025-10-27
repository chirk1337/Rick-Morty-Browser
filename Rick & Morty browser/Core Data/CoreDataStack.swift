//
//  CoreDataStack.swift
//  Rick & Morty browser
//
//  Created by Анатолий Чириков on 03.10.2025.
//

import Foundation
import CoreData
import os

final class CoreDataStack {
    static let shared = CoreDataStack(modelName: "RMDataModel")
    
    private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "App", category: "CoreData")
    let container: NSPersistentContainer
    var viewContext: NSManagedObjectContext { container.viewContext }
    
    init(modelName: String) {
        container = NSPersistentContainer(name: modelName)
        if let desc = container.persistentStoreDescriptions.first{
            desc.shouldMigrateStoreAutomatically = true
            desc.shouldInferMappingModelAutomatically = true
            desc.setOption(true as NSNumber, forKey: NSPersistentHistoryTrackingKey)
            desc.setOption(true as NSNumber, forKey: NSPersistentStoreRemoteChangeNotificationPostOptionKey)
            print("CD Will load store at ",desc.url?.path ?? "unknown url")
        } else {
            print("CD no persisant store")
        }
        
        container.loadPersistentStores { desc, error in
            if let error = error as NSError? {
                self.logPersistentError(error, at: desc.url)
            } else {
                let path = desc.url?.path ?? "nil"
                print("CD store loaded OK", path)
                self.logger.info("Store loaded: \(path, privacy: .public)")
            }
        }
        
        viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        viewContext.automaticallyMergesChangesFromParent = true
    }
    //фоновые записи
    func performBackgroundTask(_ block: @escaping (NSManagedObjectContext) -> Void) {
        container.performBackgroundTask { ctx in
            ctx.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
            block(ctx)
        }
    }
    private func logPersistentError(_ error: NSError, at url: URL?) {
        let path = url?.path ?? "nil"
            print("CoreData load error at:", url?.path ?? "nil")
            print("Domain:", error.domain, "Code:", error.code)
            print("Desc:", error.localizedDescription)
            print("UserInfo:", error.userInfo)
            if let underlying = error.userInfo[NSUnderlyingErrorKey] as? NSError {
                print("Underlying:", underlying, underlying.userInfo)
            }
        logger.error("loadPersistentStores error at \(path, privacy: .public): \(error.localizedDescription, privacy: .public)")
            // Частые коды:
            // 134100/NSPersistentStoreIncompatibleVersionHashError — нет миграции
            // 134110/NSMigrationMissingSourceModelError — не нашёл старую модель
        }
}
extension NSManagedObjectContext {
    var cd_storeURLPath: String {
        persistentStoreCoordinator?.persistentStores.first?.url?.path ?? "nil"
    }
}
