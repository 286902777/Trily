//
//  NoteThreadEntity+CoreDataProperties.swift
//  
//
//  Created by myfy on 2026/7/17.
//
//  This file was automatically generated and should not be edited.
//

public import Foundation
public import CoreData


public typealias NoteThreadEntityCoreDataPropertiesSet = NSSet

extension NoteThreadEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<NoteThreadEntity> {
        return NSFetchRequest<NoteThreadEntity>(entityName: "NoteThreadEntity")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var lastNoteText: String?
    @NSManaged public var participantAID: UUID?
    @NSManaged public var participantBID: UUID?
    @NSManaged public var unreadCount: Int64
    @NSManaged public var updatedAt: Date?

}

extension NoteThreadEntity : Identifiable {

}
