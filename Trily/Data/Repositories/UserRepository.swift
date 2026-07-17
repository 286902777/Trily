import CoreData
import Foundation

final class UserRepository {
    private static let seedPasswordHash = "654321#trily"
    private let context: NSManagedObjectContext

    var managedObjectContext: NSManagedObjectContext {
        context
    }

    init(context: NSManagedObjectContext) {
        self.context = context
    }

    func createUser(account: String, passwordHash: String, displayName: String, isGuest: Bool) throws -> UserRecord {
        let now = Date()
        let object = NSEntityDescription.insertNewObject(forEntityName: "UserEntity", into: context)
        let id = UUID()
        object.setValue(id, forKey: "id")
        object.setValue(account, forKey: "account")
        object.setValue(emailAddress(forAccount: account, displayName: displayName), forKey: "email")
        object.setValue(passwordHash, forKey: "passwordHash")
        object.setValue(displayName, forKey: "displayName")
        object.setValue("person.crop.circle", forKey: "avatarName")
        object.setValue("", forKey: "bio")
        object.setValue("", forKey: "birthday")
        object.setValue("", forKey: "location")
        object.setValue("", forKey: "gender")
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

    func user(email: String) throws -> NSManagedObject? {
        let request = NSFetchRequest<NSManagedObject>(entityName: "UserEntity")
        request.predicate = NSPredicate(
            format: "email ==[c] %@ OR account ==[c] %@",
            email,
            email
        )
        request.fetchLimit = 1
        return try context.fetch(request).first
    }

    func user(id: UUID) throws -> NSManagedObject? {
        let request = NSFetchRequest<NSManagedObject>(entityName: "UserEntity")
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        request.fetchLimit = 1
        return try context.fetch(request).first
    }

    func user(displayName: String) throws -> NSManagedObject? {
        let request = NSFetchRequest<NSManagedObject>(entityName: "UserEntity")
        request.predicate = NSPredicate(format: "displayName == %@", displayName)
        request.fetchLimit = 1
        return try context.fetch(request).first
    }

    func allUsers() throws -> [UserRecord] {
        let request = NSFetchRequest<NSManagedObject>(entityName: "UserEntity")
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: true)]
        return try context.fetch(request).map(record(from:))
    }

    func createSeedUser(account: String, email: String, displayName: String, avatarName: String, bio: String) throws -> UserRecord {
        if let existing = try user(account: account) {
            var shouldSave = false
            if (existing.value(forKey: "email") as? String ?? "").isEmpty {
                existing.setValue(email, forKey: "email")
                shouldSave = true
            }
            if (existing.value(forKey: "passwordHash") as? String ?? "").isEmpty {
                existing.setValue(Self.seedPasswordHash, forKey: "passwordHash")
                shouldSave = true
            }
            if (existing.value(forKey: "bio") as? String ?? "") != bio {
                existing.setValue(bio, forKey: "bio")
                existing.setValue(Date(), forKey: "updatedAt")
                shouldSave = true
            }
            if shouldSave {
                try context.save()
            }
            return record(from: existing)
        }

        let now = Date()
        let object = NSEntityDescription.insertNewObject(forEntityName: "UserEntity", into: context)
        object.setValue(UUID(), forKey: "id")
        object.setValue(account, forKey: "account")
        object.setValue(email, forKey: "email")
        object.setValue(Self.seedPasswordHash, forKey: "passwordHash")
        object.setValue(displayName, forKey: "displayName")
        object.setValue(avatarName, forKey: "avatarName")
        object.setValue(bio, forKey: "bio")
        object.setValue("", forKey: "birthday")
        object.setValue("", forKey: "location")
        object.setValue("", forKey: "gender")
        object.setValue(false, forKey: "isGuest")
        object.setValue(now, forKey: "createdAt")
        object.setValue(now, forKey: "updatedAt")
        try context.save()
        return record(from: object)
    }

    func record(from object: NSManagedObject) -> UserRecord {
        UserRecord(
            id: object.value(forKey: "id") as? UUID ?? UUID(),
            account: object.value(forKey: "account") as? String ?? "",
            email: object.value(forKey: "email") as? String ?? "",
            displayName: object.value(forKey: "displayName") as? String ?? "",
            avatarName: object.value(forKey: "avatarName") as? String ?? "person.crop.circle",
            bio: object.value(forKey: "bio") as? String ?? "",
            birthday: object.value(forKey: "birthday") as? String ?? "",
            location: object.value(forKey: "location") as? String ?? "",
            gender: object.value(forKey: "gender") as? String ?? "",
            isGuest: object.value(forKey: "isGuest") as? Bool ?? false
        )
    }

    private func emailAddress(forAccount account: String, displayName: String) -> String {
        if account.contains("@") {
            return account
        }
        let name = displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return "\(account)@gmail.com" }
        return "\(name)@gmail.com"
    }

    func updateProfile(
        userID: UUID,
        displayName: String,
        bio: String,
        avatarName: String,
        birthday: String? = nil,
        location: String? = nil,
        gender: String? = nil
    ) throws -> UserRecord {
        guard let object = try user(id: userID) else {
            throw RepositoryError.userNotFound
        }

        object.setValue(displayName, forKey: "displayName")
        object.setValue(bio, forKey: "bio")
        object.setValue(avatarName, forKey: "avatarName")
        if let birthday {
            object.setValue(birthday, forKey: "birthday")
        }
        if let location {
            object.setValue(location, forKey: "location")
        }
        if let gender {
            object.setValue(gender, forKey: "gender")
        }
        object.setValue(Date(), forKey: "updatedAt")
        try context.save()
        return record(from: object)
    }

    func updatePassword(account: String, passwordHash: String) throws {
        guard let object = try user(account: account) else {
            throw RepositoryError.userNotFound
        }

        object.setValue(passwordHash, forKey: "passwordHash")
        object.setValue(Date(), forKey: "updatedAt")
        try context.save()
    }

    func updatePassword(email: String, passwordHash: String) throws {
        guard let object = try user(email: email) else {
            throw RepositoryError.userNotFound
        }

        object.setValue(passwordHash, forKey: "passwordHash")
        object.setValue(Date(), forKey: "updatedAt")
        try context.save()
    }

    func deleteUser(id userID: UUID) throws {
        guard let userObject = try user(id: userID) else {
            throw RepositoryError.userNotFound
        }

        try deleteObjects(
            entityName: "UserRelationEntity",
            predicate: NSPredicate(
                format: "sourceUserID == %@ OR targetUserID == %@",
                userID as CVarArg,
                userID as CVarArg
            )
        )
        try deleteObjects(
            entityName: "PostEntity",
            predicate: NSPredicate(format: "authorID == %@", userID as CVarArg)
        )
        try deleteObjects(
            entityName: "MessageEntity",
            predicate: NSPredicate(
                format: "senderID == %@ OR receiverID == %@",
                userID as CVarArg,
                userID as CVarArg
            )
        )
        try deleteObjects(
            entityName: "MessageThreadEntity",
            predicate: NSPredicate(
                format: "participantAID == %@ OR participantBID == %@",
                userID as CVarArg,
                userID as CVarArg
            )
        )
        context.delete(userObject)
        try context.save()
    }

    func createRelation(from sourceUserID: UUID, to targetUserID: UUID, type: UserRelationType) throws {
        guard try !hasRelation(from: sourceUserID, to: targetUserID, type: type) else { return }
        let object = NSEntityDescription.insertNewObject(forEntityName: "UserRelationEntity", into: context)
        object.setValue(UUID(), forKey: "id")
        object.setValue(sourceUserID, forKey: "sourceUserID")
        object.setValue(targetUserID, forKey: "targetUserID")
        object.setValue(type.rawValue, forKey: "type")
        object.setValue(Date(), forKey: "createdAt")
        try context.save()
    }

    func followingUsers(for userID: UUID) throws -> [UserRecord] {
        try relatedUsers(
            relationPredicate: NSCompoundPredicate(andPredicateWithSubpredicates: [
                NSPredicate(format: "sourceUserID == %@", userID as CVarArg),
                NSPredicate(format: "type == %@", UserRelationType.follow.rawValue)
            ]),
            relatedUserKey: "targetUserID"
        )
    }

    func followerUsers(for userID: UUID) throws -> [UserRecord] {
        try relatedUsers(
            relationPredicate: NSCompoundPredicate(andPredicateWithSubpredicates: [
                NSPredicate(format: "targetUserID == %@", userID as CVarArg),
                NSPredicate(format: "type == %@", UserRelationType.follow.rawValue)
            ]),
            relatedUserKey: "sourceUserID"
        )
    }

    func isFollowing(currentUserID: UUID, targetUserID: UUID) throws -> Bool {
        try hasRelation(from: currentUserID, to: targetUserID, type: .follow)
    }

    func unfollowUser(currentUserID: UUID, targetUserID: UUID) throws {
        try removeRelation(from: currentUserID, to: targetUserID, type: .follow)
    }

    func blockUser(currentUserID: UUID, targetUserID: UUID) throws {
        guard currentUserID != targetUserID else { return }
        try removeRelations(between: currentUserID, and: targetUserID, type: .follow)
        try createRelation(from: currentUserID, to: targetUserID, type: .block)
    }

    func unblockUser(currentUserID: UUID, targetUserID: UUID) throws {
        let request = NSFetchRequest<NSManagedObject>(entityName: "UserRelationEntity")
        request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
            NSPredicate(format: "sourceUserID == %@", currentUserID as CVarArg),
            NSPredicate(format: "targetUserID == %@", targetUserID as CVarArg),
            NSPredicate(format: "type == %@", UserRelationType.block.rawValue)
        ])
        try context.fetch(request).forEach(context.delete)
        try context.save()
    }

    func isBlocked(currentUserID: UUID, targetUserID: UUID) throws -> Bool {
        try hasRelation(from: currentUserID, to: targetUserID, type: .block)
    }

    func blockedUserIDs(for currentUserID: UUID) throws -> Set<UUID> {
        let request = NSFetchRequest<NSManagedObject>(entityName: "UserRelationEntity")
        request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
            NSPredicate(format: "sourceUserID == %@", currentUserID as CVarArg),
            NSPredicate(format: "type == %@", UserRelationType.block.rawValue)
        ])
        return Set(try context.fetch(request).compactMap {
            $0.value(forKey: "targetUserID") as? UUID
        })
    }

    func blockedUsers(for currentUserID: UUID) throws -> [UserRecord] {
        let ids = try blockedUserIDs(for: currentUserID)
        guard !ids.isEmpty else { return [] }
        let request = NSFetchRequest<NSManagedObject>(entityName: "UserEntity")
        request.predicate = NSPredicate(format: "id IN %@", Array(ids))
        request.sortDescriptors = [NSSortDescriptor(key: "displayName", ascending: true)]
        return try context.fetch(request).map(record(from:))
    }

    func hasRelations() throws -> Bool {
        let request = NSFetchRequest<NSManagedObject>(entityName: "UserRelationEntity")
        request.fetchLimit = 1
        return try context.count(for: request) > 0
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

    private func relatedUsers(
        relationPredicate: NSPredicate,
        relatedUserKey: String
    ) throws -> [UserRecord] {
        let relationRequest = NSFetchRequest<NSManagedObject>(entityName: "UserRelationEntity")
        relationRequest.predicate = relationPredicate
        relationRequest.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
        let fetchedUserIDs = try context.fetch(relationRequest).compactMap {
            $0.value(forKey: relatedUserKey) as? UUID
        }
        var seenUserIDs = Set<UUID>()
        let userIDs = fetchedUserIDs.filter { seenUserIDs.insert($0).inserted }
        guard !userIDs.isEmpty else { return [] }

        let userRequest = NSFetchRequest<NSManagedObject>(entityName: "UserEntity")
        userRequest.predicate = NSPredicate(format: "id IN %@", userIDs)
        let usersByID: [UUID: UserRecord] = Dictionary(
            uniqueKeysWithValues: try context.fetch(userRequest).compactMap { object -> (UUID, UserRecord)? in
            guard let id = object.value(forKey: "id") as? UUID else { return nil }
            return (id, record(from: object))
            }
        )
        return userIDs.compactMap { usersByID[$0] }
    }

    private func removeRelation(from sourceUserID: UUID, to targetUserID: UUID, type: UserRelationType) throws {
        let request = NSFetchRequest<NSManagedObject>(entityName: "UserRelationEntity")
        request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
            NSPredicate(format: "sourceUserID == %@", sourceUserID as CVarArg),
            NSPredicate(format: "targetUserID == %@", targetUserID as CVarArg),
            NSPredicate(format: "type == %@", type.rawValue)
        ])
        try context.fetch(request).forEach(context.delete)
        try context.save()
    }

    private func hasRelation(from sourceUserID: UUID, to targetUserID: UUID, type: UserRelationType) throws -> Bool {
        let request = NSFetchRequest<NSManagedObject>(entityName: "UserRelationEntity")
        request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
            NSPredicate(format: "sourceUserID == %@", sourceUserID as CVarArg),
            NSPredicate(format: "targetUserID == %@", targetUserID as CVarArg),
            NSPredicate(format: "type == %@", type.rawValue)
        ])
        request.fetchLimit = 1
        return try context.count(for: request) > 0
    }

    private func removeRelations(between firstUserID: UUID, and secondUserID: UUID, type: UserRelationType) throws {
        let request = NSFetchRequest<NSManagedObject>(entityName: "UserRelationEntity")
        request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
            NSPredicate(format: "type == %@", type.rawValue),
            NSCompoundPredicate(orPredicateWithSubpredicates: [
                NSCompoundPredicate(andPredicateWithSubpredicates: [
                    NSPredicate(format: "sourceUserID == %@", firstUserID as CVarArg),
                    NSPredicate(format: "targetUserID == %@", secondUserID as CVarArg)
                ]),
                NSCompoundPredicate(andPredicateWithSubpredicates: [
                    NSPredicate(format: "sourceUserID == %@", secondUserID as CVarArg),
                    NSPredicate(format: "targetUserID == %@", firstUserID as CVarArg)
                ])
            ])
        ])
        try context.fetch(request).forEach(context.delete)
        try context.save()
    }

    private func deleteObjects(entityName: String, predicate: NSPredicate) throws {
        let request = NSFetchRequest<NSManagedObject>(entityName: entityName)
        request.predicate = predicate
        let objects = try context.fetch(request)
        objects.forEach(context.delete)
    }

    enum RepositoryError: Error, Equatable {
        case userNotFound
    }
}
