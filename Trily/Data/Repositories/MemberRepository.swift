import CoreData
import Foundation

final class MemberRepository {
    private static let seedPasswordHash = "654321#trily"
    private let context: NSManagedObjectContext

    var managedObjectContext: NSManagedObjectContext {
        context
    }

    init(context: NSManagedObjectContext) {
        self.context = context
    }

    func createMember(account: String, passwordHash: String, displayName: String, isGuest: Bool) throws -> MemberRecord {
        let now = Date()
        let object = NSEntityDescription.insertNewObject(forEntityName: "MemberEntity", into: context)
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

    func member(account: String) throws -> NSManagedObject? {
        let request = NSFetchRequest<NSManagedObject>(entityName: "MemberEntity")
        request.predicate = NSPredicate(format: "account == %@", account)
        request.fetchLimit = 1
        return try context.fetch(request).first
    }

    func member(email: String) throws -> NSManagedObject? {
        let request = NSFetchRequest<NSManagedObject>(entityName: "MemberEntity")
        request.predicate = NSPredicate(
            format: "email ==[c] %@ OR account ==[c] %@",
            email,
            email
        )
        request.fetchLimit = 1
        return try context.fetch(request).first
    }

    func member(id: UUID) throws -> NSManagedObject? {
        let request = NSFetchRequest<NSManagedObject>(entityName: "MemberEntity")
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        request.fetchLimit = 1
        return try context.fetch(request).first
    }

    func member(displayName: String) throws -> NSManagedObject? {
        let request = NSFetchRequest<NSManagedObject>(entityName: "MemberEntity")
        request.predicate = NSPredicate(format: "displayName == %@", displayName)
        request.fetchLimit = 1
        return try context.fetch(request).first
    }

    func allMembers() throws -> [MemberRecord] {
        let request = NSFetchRequest<NSManagedObject>(entityName: "MemberEntity")
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: true)]
        return try context.fetch(request).map(record(from:))
    }

    func createSeedMember(account: String, email: String, displayName: String, avatarName: String, bio: String) throws -> MemberRecord {
        if let existing = try member(account: account) {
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
        let object = NSEntityDescription.insertNewObject(forEntityName: "MemberEntity", into: context)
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

    func record(from object: NSManagedObject) -> MemberRecord {
        MemberRecord(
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
        memberID: UUID,
        displayName: String,
        bio: String,
        avatarName: String,
        birthday: String? = nil,
        location: String? = nil,
        gender: String? = nil
    ) throws -> MemberRecord {
        guard let object = try member(id: memberID) else {
            throw RepositoryError.memberNotFound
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
        guard let object = try member(account: account) else {
            throw RepositoryError.memberNotFound
        }

        object.setValue(passwordHash, forKey: "passwordHash")
        object.setValue(Date(), forKey: "updatedAt")
        try context.save()
    }

    func updatePassword(email: String, passwordHash: String) throws {
        guard let object = try member(email: email) else {
            throw RepositoryError.memberNotFound
        }

        object.setValue(passwordHash, forKey: "passwordHash")
        object.setValue(Date(), forKey: "updatedAt")
        try context.save()
    }

    func deleteMember(id memberID: UUID) throws {
        guard let memberObject = try member(id: memberID) else {
            throw RepositoryError.memberNotFound
        }

        try deleteObjects(
            entityName: "MemberRelationEntity",
            predicate: NSPredicate(
                format: "sourceMemberID == %@ OR targetMemberID == %@",
                memberID as CVarArg,
                memberID as CVarArg
            )
        )
        let hostedActivityIDs = try activityIDs(hostedBy: memberID)
        let joinedActivityIDs = try activityIDs(joinedBy: memberID)
        try decrementParticipantCounts(
            for: joinedActivityIDs.filter { !hostedActivityIDs.contains($0) }
        )
        var joinPredicates = [NSPredicate(format: "memberID == %@", memberID as CVarArg)]
        if !hostedActivityIDs.isEmpty {
            joinPredicates.append(NSPredicate(format: "activityID IN %@", hostedActivityIDs))
        }
        try deleteObjects(
            entityName: "TravelActivityJoinEntity",
            predicate: NSCompoundPredicate(orPredicateWithSubpredicates: joinPredicates)
        )
        try deleteObjects(
            entityName: "TravelActivityEntity",
            predicate: NSPredicate(format: "hostMemberID == %@", memberID as CVarArg)
        )
        try deleteObjects(
            entityName: "EntryEntity",
            predicate: NSPredicate(format: "authorID == %@", memberID as CVarArg)
        )
        try deleteObjects(
            entityName: "NoteEntity",
            predicate: NSPredicate(
                format: "senderID == %@ OR receiverID == %@",
                memberID as CVarArg,
                memberID as CVarArg
            )
        )
        try deleteObjects(
            entityName: "NoteThreadEntity",
            predicate: NSPredicate(
                format: "participantAID == %@ OR participantBID == %@",
                memberID as CVarArg,
                memberID as CVarArg
            )
        )
        context.delete(memberObject)
        try context.save()
    }

    func createRelation(from sourceMemberID: UUID, to targetMemberID: UUID, type: MemberRelationType) throws {
        guard try !hasRelation(from: sourceMemberID, to: targetMemberID, type: type) else { return }
        let object = NSEntityDescription.insertNewObject(forEntityName: "MemberRelationEntity", into: context)
        object.setValue(UUID(), forKey: "id")
        object.setValue(sourceMemberID, forKey: "sourceMemberID")
        object.setValue(targetMemberID, forKey: "targetMemberID")
        object.setValue(type.rawValue, forKey: "type")
        object.setValue(Date(), forKey: "createdAt")
        try context.save()
    }

    func connectedMembers(for memberID: UUID) throws -> [MemberRecord] {
        try relatedMembers(
            relationPredicate: NSCompoundPredicate(andPredicateWithSubpredicates: [
                NSPredicate(format: "sourceMemberID == %@", memberID as CVarArg),
                NSPredicate(format: "type == %@", MemberRelationType.connect.rawValue)
            ]),
            relatedMemberKey: "targetMemberID"
        )
    }

    func connectorMembers(for memberID: UUID) throws -> [MemberRecord] {
        try relatedMembers(
            relationPredicate: NSCompoundPredicate(andPredicateWithSubpredicates: [
                NSPredicate(format: "targetMemberID == %@", memberID as CVarArg),
                NSPredicate(format: "type == %@", MemberRelationType.connect.rawValue)
            ]),
            relatedMemberKey: "sourceMemberID"
        )
    }

    func isConnected(currentMemberID: UUID, targetMemberID: UUID) throws -> Bool {
        try hasRelation(from: currentMemberID, to: targetMemberID, type: .connect)
    }

    func hasReciprocalConnection(between firstMemberID: UUID, and secondMemberID: UUID) throws -> Bool {
        guard firstMemberID != secondMemberID else { return false }
        return try hasRelation(from: firstMemberID, to: secondMemberID, type: .connect)
            && hasRelation(from: secondMemberID, to: firstMemberID, type: .connect)
    }

    func disconnectMember(currentMemberID: UUID, targetMemberID: UUID) throws {
        try removeRelation(from: currentMemberID, to: targetMemberID, type: .connect)
    }

    func blockMember(currentMemberID: UUID, targetMemberID: UUID) throws {
        guard currentMemberID != targetMemberID else { return }
        try removeRelations(between: currentMemberID, and: targetMemberID, type: .connect)
        try createRelation(from: currentMemberID, to: targetMemberID, type: .block)
    }

    func unblockMember(currentMemberID: UUID, targetMemberID: UUID) throws {
        let request = NSFetchRequest<NSManagedObject>(entityName: "MemberRelationEntity")
        request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
            NSPredicate(format: "sourceMemberID == %@", currentMemberID as CVarArg),
            NSPredicate(format: "targetMemberID == %@", targetMemberID as CVarArg),
            NSPredicate(format: "type == %@", MemberRelationType.block.rawValue)
        ])
        try context.fetch(request).forEach(context.delete)
        try context.save()
    }

    func isBlocked(currentMemberID: UUID, targetMemberID: UUID) throws -> Bool {
        try hasRelation(from: currentMemberID, to: targetMemberID, type: .block)
    }

    func blockedMemberIDs(for currentMemberID: UUID) throws -> Set<UUID> {
        let request = NSFetchRequest<NSManagedObject>(entityName: "MemberRelationEntity")
        request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
            NSPredicate(format: "sourceMemberID == %@", currentMemberID as CVarArg),
            NSPredicate(format: "type == %@", MemberRelationType.block.rawValue)
        ])
        return Set(try context.fetch(request).compactMap {
            $0.value(forKey: "targetMemberID") as? UUID
        })
    }

    func blockedMembers(for currentMemberID: UUID) throws -> [MemberRecord] {
        let ids = try blockedMemberIDs(for: currentMemberID)
        guard !ids.isEmpty else { return [] }
        let request = NSFetchRequest<NSManagedObject>(entityName: "MemberEntity")
        request.predicate = NSPredicate(format: "id IN %@", Array(ids))
        request.sortDescriptors = [NSSortDescriptor(key: "displayName", ascending: true)]
        return try context.fetch(request).map(record(from:))
    }

    func hasRelations() throws -> Bool {
        let request = NSFetchRequest<NSManagedObject>(entityName: "MemberRelationEntity")
        request.fetchLimit = 1
        return try context.count(for: request) > 0
    }

    func profileStats(for memberID: UUID) throws -> MemberProfileStats {
        let connected = try countRelations(source: memberID, target: nil, type: .connect)
        let connections = try countRelations(source: nil, target: memberID, type: .connect)
        let blocked = try countRelations(source: memberID, target: nil, type: .block)
        return MemberProfileStats(connectedCount: connected, connectorCount: connections, blockedCount: blocked)
    }

    private func countRelations(source: UUID?, target: UUID?, type: MemberRelationType) throws -> Int {
        let request = NSFetchRequest<NSManagedObject>(entityName: "MemberRelationEntity")
        var predicates = [NSPredicate(format: "type == %@", type.rawValue)]
        if let source {
            predicates.append(NSPredicate(format: "sourceMemberID == %@", source as CVarArg))
        }
        if let target {
            predicates.append(NSPredicate(format: "targetMemberID == %@", target as CVarArg))
        }
        request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: predicates)
        return try context.count(for: request)
    }

    private func relatedMembers(
        relationPredicate: NSPredicate,
        relatedMemberKey: String
    ) throws -> [MemberRecord] {
        let relationRequest = NSFetchRequest<NSManagedObject>(entityName: "MemberRelationEntity")
        relationRequest.predicate = relationPredicate
        relationRequest.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
        let fetchedMemberIDs = try context.fetch(relationRequest).compactMap {
            $0.value(forKey: relatedMemberKey) as? UUID
        }
        var seenMemberIDs = Set<UUID>()
        let memberIDs = fetchedMemberIDs.filter { seenMemberIDs.insert($0).inserted }
        guard !memberIDs.isEmpty else { return [] }

        let memberRequest = NSFetchRequest<NSManagedObject>(entityName: "MemberEntity")
        memberRequest.predicate = NSPredicate(format: "id IN %@", memberIDs)
        let membersByID: [UUID: MemberRecord] = Dictionary(
            uniqueKeysWithValues: try context.fetch(memberRequest).compactMap { object -> (UUID, MemberRecord)? in
            guard let id = object.value(forKey: "id") as? UUID else { return nil }
            return (id, record(from: object))
            }
        )
        return memberIDs.compactMap { membersByID[$0] }
    }

    private func removeRelation(from sourceMemberID: UUID, to targetMemberID: UUID, type: MemberRelationType) throws {
        let request = NSFetchRequest<NSManagedObject>(entityName: "MemberRelationEntity")
        request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
            NSPredicate(format: "sourceMemberID == %@", sourceMemberID as CVarArg),
            NSPredicate(format: "targetMemberID == %@", targetMemberID as CVarArg),
            NSPredicate(format: "type == %@", type.rawValue)
        ])
        try context.fetch(request).forEach(context.delete)
        try context.save()
    }

    private func hasRelation(from sourceMemberID: UUID, to targetMemberID: UUID, type: MemberRelationType) throws -> Bool {
        let request = NSFetchRequest<NSManagedObject>(entityName: "MemberRelationEntity")
        request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
            NSPredicate(format: "sourceMemberID == %@", sourceMemberID as CVarArg),
            NSPredicate(format: "targetMemberID == %@", targetMemberID as CVarArg),
            NSPredicate(format: "type == %@", type.rawValue)
        ])
        request.fetchLimit = 1
        return try context.count(for: request) > 0
    }

    private func removeRelations(between firstMemberID: UUID, and secondMemberID: UUID, type: MemberRelationType) throws {
        let request = NSFetchRequest<NSManagedObject>(entityName: "MemberRelationEntity")
        request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
            NSPredicate(format: "type == %@", type.rawValue),
            NSCompoundPredicate(orPredicateWithSubpredicates: [
                NSCompoundPredicate(andPredicateWithSubpredicates: [
                    NSPredicate(format: "sourceMemberID == %@", firstMemberID as CVarArg),
                    NSPredicate(format: "targetMemberID == %@", secondMemberID as CVarArg)
                ]),
                NSCompoundPredicate(andPredicateWithSubpredicates: [
                    NSPredicate(format: "sourceMemberID == %@", secondMemberID as CVarArg),
                    NSPredicate(format: "targetMemberID == %@", firstMemberID as CVarArg)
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

    private func activityIDs(hostedBy memberID: UUID) throws -> [UUID] {
        let request = NSFetchRequest<NSManagedObject>(entityName: "TravelActivityEntity")
        request.predicate = NSPredicate(format: "hostMemberID == %@", memberID as CVarArg)
        return try context.fetch(request).compactMap { $0.value(forKey: "id") as? UUID }
    }

    private func activityIDs(joinedBy memberID: UUID) throws -> [UUID] {
        let request = NSFetchRequest<NSManagedObject>(entityName: "TravelActivityJoinEntity")
        request.predicate = NSPredicate(format: "memberID == %@", memberID as CVarArg)
        return try context.fetch(request).compactMap { $0.value(forKey: "activityID") as? UUID }
    }

    private func decrementParticipantCounts(for activityIDs: [UUID]) throws {
        guard !activityIDs.isEmpty else { return }
        let request = NSFetchRequest<NSManagedObject>(entityName: "TravelActivityEntity")
        request.predicate = NSPredicate(format: "id IN %@", activityIDs)
        for activity in try context.fetch(request) {
            let count = activity.value(forKey: "participantCount") as? Int64 ?? 0
            activity.setValue(max(0, count - 1), forKey: "participantCount")
        }
    }

    enum RepositoryError: Error, Equatable {
        case memberNotFound
    }
}
