//
//  PostLikeEntity+CoreDataProperties.swift
//  
//
//  Created by myfy on 2026/7/17.
//
//  This file was automatically generated and should not be edited.
//

public import Foundation
public import CoreData


public typealias PostLikeEntityCoreDataPropertiesSet = NSSet

extension PostLikeEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<PostLikeEntity> {
        return NSFetchRequest<PostLikeEntity>(entityName: "PostLikeEntity")
    }

    @NSManaged public var createdAt: Date?
    @NSManaged public var id: UUID?
    @NSManaged public var postID: UUID?
    @NSManaged public var userID: UUID?

}

extension PostLikeEntity : Identifiable {

}
