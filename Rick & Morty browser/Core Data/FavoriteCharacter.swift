//
//  FavoriteCharacter.swift
//  Rick & Morty browser
//
//  Created by Анатолий Чириков on 03.10.2025.
//

import Foundation
import CoreData

@objc(FavoriteCharacter)
public final class FavoriteCharacter: NSManagedObject {
    @nonobjc public class  func fetchRequest() -> NSFetchRequest<FavoriteCharacter> {
        NSFetchRequest<FavoriteCharacter>(entityName: "FavoriteCharacter")
    }
    
    @NSManaged public var id: Int64
    @NSManaged public var name: String
    @NSManaged public var status: String?
    @NSManaged public var species: String?
    @NSManaged public var gender: String?
    @NSManaged public var imageURL: String
    @NSManaged public var createdAt: Date
    @NSManaged public var episodesIDs: [Int]?
    
    public override func awakeFromInsert() {
        super.awakeFromInsert()
        createdAt = Date()
    }
}
