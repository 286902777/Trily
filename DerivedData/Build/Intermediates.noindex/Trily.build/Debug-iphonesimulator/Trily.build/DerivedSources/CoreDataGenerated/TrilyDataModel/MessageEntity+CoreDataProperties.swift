//
//  MessageEntity+CoreDataProperties.swift
//  
//
//  Created by myfy on 2026/7/14.
//
//  This file was automatically generated and should not be edited.
//

public import Foundation
public import CoreData


public typealias MessageEntityCoreDataPropertiesSet = NSSet

extension MessageEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<MessageEntity> {
        return NSFetchRequest<MessageEntity>(entityName: "MessageEntity")
    }

    @NSManaged public var createdAt: Date?
    @NSManaged public var id: UUID?
    @NSManaged public var isRead: Bool
    @NSManaged public var receiverID: UUID?
    @NSManaged public var senderID: UUID?
    @NSManaged public var text: String?
    @NSManaged public var threadID: UUID?

}

extension MessageEntity : Identifiable {

}
