import CoreData
import Foundation

final class UserRepository {
    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext) {
        self.context = context
    }

    func createUser(account: String, passwordHash: String, displayName: String, isGuest: Bool) throws -> UserRecord {
        let now = Date()
        let object = NSEntityDescription.insertNewObject(forEntityName: "UserEntity", into: context)
        let id = UUID()
        object.setValue(id, forKey: "id")
        object.setValue(account, forKey: "account")
        object.setValue(passwordHash, forKey: "passwordHash")
        object.setValue(displayName, forKey: "displayName")
        object.setValue("person.crop.circle", forKey: "avatarName")
        object.setValue("", forKey: "bio")
        object.setValue(isGuest, forKey: "isGuest")
        object.setValue(now, forKey: "createdAt")
        object.setValue(now, forKey: "updatedAt")
        try context.save()
        return record(from: object)
    }

    func user(account: String) throws -> NSManagedObject? {
        let request = NSFetchRequest<NSManagedObject>(entityName: "UserEntity")
        request.predicate = NSPredicate(format: "account == %@", account)
        request.fetchLimit = 1
        return try context.fetch(request).first
    }

    func user(id: UUID) throws -> NSManagedObject? {
        let request = NSFetchRequest<NSManagedObject>(entityName: "UserEntity")
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        request.fetchLimit = 1
        return try context.fetch(request).first
    }

    func record(from object: NSManagedObject) -> UserRecord {
        UserRecord(
            id: object.value(forKey: "id") as? UUID ?? UUID(),
            account: object.value(forKey: "account") as? String ?? "",
            displayName: object.value(forKey: "displayName") as? String ?? "",
            avatarName: object.value(forKey: "avatarName") as? String ?? "person.crop.circle",
            bio: object.value(forKey: "bio") as? String ?? "",
            isGuest: object.value(forKey: "isGuest") as? Bool ?? false
        )
    }

    func updateProfile(userID: UUID, displayName: String, bio: String, avatarName: String) throws -> UserRecord {
        guard let object = try user(id: userID) else {
            throw RepositoryError.userNotFound
        }

        object.setValue(displayName, forKey: "displayName")
        object.setValue(bio, forKey: "bio")
        object.setValue(avatarName, forKey: "avatarName")
        object.setValue(Date(), forKey: "updatedAt")
        try context.save()
        return record(from: object)
    }

    func createRelation(from sourceUserID: UUID, to targetUserID: UUID, type: UserRelationType) throws {
        let object = NSEntityDescription.insertNewObject(forEntityName: "UserRelationEntity", into: context)
        object.setValue(UUID(), forKey: "id")
        object.setValue(sourceUserID, forKey: "sourceUserID")
        object.setValue(targetUserID, forKey: "targetUserID")
        object.setValue(type.rawValue, forKey: "type")
        object.setValue(Date(), forKey: "createdAt")
        try context.save()
    }

    func profileStats(for userID: UUID) throws -> UserProfileStats {
        let following = try countRelations(source: userID, target: nil, type: .follow)
        let followers = try countRelations(source: nil, target: userID, type: .follow)
        let blocked = try countRelations(source: userID, target: nil, type: .block)
        return UserProfileStats(followingCount: following, followerCount: followers, blockedCount: blocked)
    }

    private func countRelations(source: UUID?, target: UUID?, type: UserRelationType) throws -> Int {
        let request = NSFetchRequest<NSManagedObject>(entityName: "UserRelationEntity")
        var predicates = [NSPredicate(format: "type == %@", type.rawValue)]
        if let source {
            predicates.append(NSPredicate(format: "sourceUserID == %@", source as CVarArg))
        }
        if let target {
            predicates.append(NSPredicate(format: "targetUserID == %@", target as CVarArg))
        }
        request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: predicates)
        return try context.count(for: request)
    }

    enum RepositoryError: Error, Equatable {
        case userNotFound
    }
}
