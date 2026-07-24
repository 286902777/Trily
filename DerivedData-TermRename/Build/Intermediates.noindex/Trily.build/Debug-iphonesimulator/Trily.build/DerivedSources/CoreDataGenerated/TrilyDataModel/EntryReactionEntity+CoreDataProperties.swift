//
//  EntryReactionEntity+CoreDataProperties.swift
//  
//
//  Created by myfy on 2026/7/17.
//
//  This file was automatically generated and should not be edited.
//

public import Foundation
public import CoreData


public typealias EntryReactionEntityCoreDataPropertiesSet = NSSet

extension EntryReactionEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<EntryReactionEntity> {
        return NSFetchRequest<EntryReactionEntity>(entityName: "EntryReactionEntity")
    }

    @NSManaged public var createdAt: Date?
    @NSManaged public var id: UUID?
    @NSManaged public var entryID: UUID?
    @NSManaged public var memberID: UUID?

}

extension EntryReactionEntity : Identifiable {

}
