//
//  MessageThreadEntity+CoreDataProperties.swift
//  
//
//  Created by myfy on 2026/7/17.
//
//  This file was automatically generated and should not be edited.
//

public import Foundation
public import CoreData


public typealias MessageThreadEntityCoreDataPropertiesSet = NSSet

extension MessageThreadEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<MessageThreadEntity> {
        return NSFetchRequest<MessageThreadEntity>(entityName: "MessageThreadEntity")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var lastMessageText: String?
    @NSManaged public var participantAID: UUID?
    @NSManaged public var participantBID: UUID?
    @NSManaged public var unreadCount: Int64
    @NSManaged public var updatedAt: Date?

}

extension MessageThreadEntity : Identifiable {

}
