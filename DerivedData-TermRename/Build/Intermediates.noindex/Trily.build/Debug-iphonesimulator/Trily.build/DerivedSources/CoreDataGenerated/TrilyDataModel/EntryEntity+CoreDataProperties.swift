//
//  EntryEntity+CoreDataProperties.swift
//  
//
//  Created by myfy on 2026/7/17.
//
//  This file was automatically generated and should not be edited.
//

public import Foundation
public import CoreData


public typealias EntryEntityCoreDataPropertiesSet = NSSet

extension EntryEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<EntryEntity> {
        return NSFetchRequest<EntryEntity>(entityName: "EntryEntity")
    }

    @NSManaged public var authorID: UUID?
    @NSManaged public var replyCount: Int64
    @NSManaged public var content: String?
    @NSManaged public var createdAt: Date?
    @NSManaged public var id: UUID?
    @NSManaged public var imageName: String?
    @NSManaged public var reactionCount: Int64
    @NSManaged public var entryType: String?
    @NSManaged public var theme: String?
    @NSManaged public var updatedAt: Date?

}

extension EntryEntity : Identifiable {

}
