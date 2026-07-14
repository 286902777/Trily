//
//  PostEntity+CoreDataProperties.swift
//  
//
//  Created by myfy on 2026/7/14.
//
//  This file was automatically generated and should not be edited.
//

public import Foundation
public import CoreData


public typealias PostEntityCoreDataPropertiesSet = NSSet

extension PostEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<PostEntity> {
        return NSFetchRequest<PostEntity>(entityName: "PostEntity")
    }

    @NSManaged public var authorID: UUID?
    @NSManaged public var commentCount: Int64
    @NSManaged public var content: String?
    @NSManaged public var createdAt: Date?
    @NSManaged public var id: UUID?
    @NSManaged public var imageName: String?
    @NSManaged public var likeCount: Int64
    @NSManaged public var updatedAt: Date?

}

extension PostEntity : Identifiable {

}
