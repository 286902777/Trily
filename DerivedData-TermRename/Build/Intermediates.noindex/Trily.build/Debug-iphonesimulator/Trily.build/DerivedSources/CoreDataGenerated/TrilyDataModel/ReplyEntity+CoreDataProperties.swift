//
//  ReplyEntity+CoreDataProperties.swift
//  
//
//  Created by myfy on 2026/7/17.
//
//  This file was automatically generated and should not be edited.
//

public import Foundation
public import CoreData


public typealias ReplyEntityCoreDataPropertiesSet = NSSet

extension ReplyEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<ReplyEntity> {
        return NSFetchRequest<ReplyEntity>(entityName: "ReplyEntity")
    }

    @NSManaged public var authorID: UUID?
    @NSManaged public var content: String?
    @NSManaged public var createdAt: Date?
    @NSManaged public var id: UUID?
    @NSManaged public var entryID: UUID?

}

extension ReplyEntity : Identifiable {

}
