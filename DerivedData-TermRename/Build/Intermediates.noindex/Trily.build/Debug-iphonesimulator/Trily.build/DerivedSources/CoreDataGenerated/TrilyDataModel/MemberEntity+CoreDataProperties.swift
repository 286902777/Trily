//
//  MemberEntity+CoreDataProperties.swift
//  
//
//  Created by myfy on 2026/7/17.
//
//  This file was automatically generated and should not be edited.
//

public import Foundation
public import CoreData


public typealias MemberEntityCoreDataPropertiesSet = NSSet

extension MemberEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<MemberEntity> {
        return NSFetchRequest<MemberEntity>(entityName: "MemberEntity")
    }

    @NSManaged public var account: String?
    @NSManaged public var avatarName: String?
    @NSManaged public var bio: String?
    @NSManaged public var birthday: String?
    @NSManaged public var createdAt: Date?
    @NSManaged public var displayName: String?
    @NSManaged public var email: String?
    @NSManaged public var gender: String?
    @NSManaged public var id: UUID?
    @NSManaged public var isGuest: Bool
    @NSManaged public var location: String?
    @NSManaged public var passwordHash: String?
    @NSManaged public var updatedAt: Date?

}

extension MemberEntity : Identifiable {

}
