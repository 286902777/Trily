//
//  UserRelationEntity+CoreDataProperties.swift
//  
//
//  Created by myfy on 2026/7/17.
//
//  This file was automatically generated and should not be edited.
//

public import Foundation
public import CoreData


public typealias UserRelationEntityCoreDataPropertiesSet = NSSet

extension UserRelationEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<UserRelationEntity> {
        return NSFetchRequest<UserRelationEntity>(entityName: "UserRelationEntity")
    }

    @NSManaged public var createdAt: Date?
    @NSManaged public var id: UUID?
    @NSManaged public var sourceUserID: UUID?
    @NSManaged public var targetUserID: UUID?
    @NSManaged public var type: String?

}

extension UserRelationEntity : Identifiable {

}
