import CoreData
import Foundation

final class EntryRepository {
    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext) {
        self.context = context
        try? backfillLegacyEntryTypes()
    }

    func seedEntriesIfNeeded(authorID: UUID) throws {
        guard try fetchEntries().isEmpty else { return }

        let samples = [
            "Polishing the first Trily experience today.",
            "The custom tab bar gives the product room to grow.",
            "The local Core Data schema is ready for members, entries, and notes."
        ]

        for (index, content) in samples.enumerated() {
            let now = Date().addingTimeInterval(TimeInterval(-index * 3_600))
            let object = NSEntityDescription.insertNewObject(forEntityName: "EntryEntity", into: context)
            object.setValue(UUID(), forKey: "id")
            object.setValue(authorID, forKey: "authorID")
            object.setValue(EntryType.dynamic.rawValue, forKey: "entryType")
            object.setValue("Theme", forKey: "theme")
            object.setValue(content, forKey: "content")
            object.setValue("photo", forKey: "imageName")
            object.setValue(Int64(12 + index * 5), forKey: "reactionCount")
            object.setValue(Int64(2 + index), forKey: "replyCount")
            object.setValue(now, forKey: "createdAt")
            object.setValue(now, forKey: "updatedAt")
        }

        try context.save()
    }

    func fetchEntries() throws -> [EntryRecord] {
        let request = NSFetchRequest<NSManagedObject>(entityName: "EntryEntity")
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
        return try context.fetch(request).map(record(from:))
    }

    func fetchEntry(id: UUID) throws -> EntryRecord? {
        let request = NSFetchRequest<NSManagedObject>(entityName: "EntryEntity")
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        request.fetchLimit = 1
        return try context.fetch(request).first.map(record(from:))
    }

    func isEntryReacted(entryID: UUID, memberID: UUID) throws -> Bool {
        try reactionObject(entryID: entryID, memberID: memberID) != nil
    }

    @discardableResult
    func toggleEntryReaction(entryID: UUID, memberID: UUID) throws -> EntryReactionState {
        let entryRequest = NSFetchRequest<NSManagedObject>(entityName: "EntryEntity")
        entryRequest.predicate = NSPredicate(format: "id == %@", entryID as CVarArg)
        entryRequest.fetchLimit = 1
        guard let entry = try context.fetch(entryRequest).first else {
            throw RepositoryError.entryNotFound
        }

        let storedCount = entry.value(forKey: "reactionCount") as? Int64 ?? 0
        let isReacted: Bool
        let updatedCount: Int64
        if let existingReaction = try reactionObject(entryID: entryID, memberID: memberID) {
            context.delete(existingReaction)
            isReacted = false
            updatedCount = max(0, storedCount - 1)
        } else {
            let reaction = NSEntityDescription.insertNewObject(forEntityName: "EntryReactionEntity", into: context)
            reaction.setValue(UUID(), forKey: "id")
            reaction.setValue(entryID, forKey: "entryID")
            reaction.setValue(memberID, forKey: "memberID")
            reaction.setValue(Date(), forKey: "createdAt")
            isReacted = true
            updatedCount = storedCount + 1
        }

        entry.setValue(updatedCount, forKey: "reactionCount")
        entry.setValue(Date(), forKey: "updatedAt")
        try context.save()
        return EntryReactionState(entryID: entryID, memberID: memberID, isReacted: isReacted, reactionCount: updatedCount)
    }

    func createSeedReactionIfNeeded(entryID: UUID, memberID: UUID, createdAt: Date = Date()) throws {
        guard try reactionObject(entryID: entryID, memberID: memberID) == nil else { return }

        let entryRequest = NSFetchRequest<NSManagedObject>(entityName: "EntryEntity")
        entryRequest.predicate = NSPredicate(format: "id == %@", entryID as CVarArg)
        entryRequest.fetchLimit = 1
        guard let entry = try context.fetch(entryRequest).first else {
            throw RepositoryError.entryNotFound
        }

        let reaction = NSEntityDescription.insertNewObject(forEntityName: "EntryReactionEntity", into: context)
        reaction.setValue(UUID(), forKey: "id")
        reaction.setValue(entryID, forKey: "entryID")
        reaction.setValue(memberID, forKey: "memberID")
        reaction.setValue(createdAt, forKey: "createdAt")

        let storedCount = entry.value(forKey: "reactionCount") as? Int64 ?? 0
        entry.setValue(storedCount + 1, forKey: "reactionCount")
        entry.setValue(createdAt, forKey: "updatedAt")
        try context.save()
    }

    func fetchHomeEntries(currentMemberID: UUID) throws -> [EntryRecord] {
        let blockedMemberIDs = try blockedMemberIDs(for: currentMemberID)
        var predicates = [
            NSPredicate(format: "entryType == %@", EntryType.dynamic.rawValue)
        ]
        if !blockedMemberIDs.isEmpty {
            predicates.append(NSPredicate(format: "NOT (authorID IN %@)", blockedMemberIDs))
        }

        let request = NSFetchRequest<NSManagedObject>(entityName: "EntryEntity")
        request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: predicates)
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]

        return try context.fetch(request)
            .map(record(from:))
            .sorted { lhs, rhs in
                let lhsIsHot = lhs.reactionCount >= 300
                let rhsIsHot = rhs.reactionCount >= 300
                if lhsIsHot != rhsIsHot {
                    return lhsIsHot
                }
                return lhs.createdAt > rhs.createdAt
            }
    }

    func fetchFeedDynamics(currentMemberID: UUID) throws -> [EntryRecord] {
        var predicates = [
            NSPredicate(format: "entryType == %@", EntryType.video.rawValue)
        ]
        let blockedMemberIDs = try blockedMemberIDs(for: currentMemberID)
        if !blockedMemberIDs.isEmpty {
            predicates.append(NSPredicate(format: "NOT (authorID IN %@)", blockedMemberIDs))
        }

        let request = NSFetchRequest<NSManagedObject>(entityName: "EntryEntity")
        request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: predicates)
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
        return try context.fetch(request).map(record(from:))
    }

    func hasEntries() throws -> Bool {
        let request = NSFetchRequest<NSManagedObject>(entityName: "EntryEntity")
        request.fetchLimit = 1
        return try context.count(for: request) > 0
    }

    func fetchEntries(authorID: UUID) throws -> [EntryRecord] {
        let request = NSFetchRequest<NSManagedObject>(entityName: "EntryEntity")
        request.predicate = NSPredicate(format: "authorID == %@", authorID as CVarArg)
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
        return try context.fetch(request).map(record(from:))
    }

    func fetchImageEntries() throws -> [EntryRecord] {
        try fetchEntries().filter { $0.type == .dynamic }
    }

    func fetchVideoEntries() throws -> [EntryRecord] {
        try fetchEntries().filter { $0.type == .video }
    }

    func createVideoEntry(
        authorID: UUID,
        content: String,
        videoFileName: String,
        theme: String = "Video"
    ) throws -> EntryRecord {
        try validateAuthor(id: authorID)
        let now = Date()
        let object = NSEntityDescription.insertNewObject(forEntityName: "EntryEntity", into: context)
        object.setValue(UUID(), forKey: "id")
        object.setValue(authorID, forKey: "authorID")
        object.setValue(EntryType.video.rawValue, forKey: "entryType")
        object.setValue(normalizedTheme(theme), forKey: "theme")
        object.setValue(content, forKey: "content")
        object.setValue(LocalVideoStore.entryImagePrefix + videoFileName, forKey: "imageName")
        object.setValue(Int64(0), forKey: "reactionCount")
        object.setValue(Int64(0), forKey: "replyCount")
        object.setValue(now, forKey: "createdAt")
        object.setValue(now, forKey: "updatedAt")
        try context.save()
        return record(from: object)
    }

    func createDynamicEntry(
        authorID: UUID,
        theme: String,
        content: String,
        imageFileNames: [String]
    ) throws -> EntryRecord {
        try validateAuthor(id: authorID)
        let now = Date()
        let object = NSEntityDescription.insertNewObject(forEntityName: "EntryEntity", into: context)
        object.setValue(UUID(), forKey: "id")
        object.setValue(authorID, forKey: "authorID")
        object.setValue(EntryType.dynamic.rawValue, forKey: "entryType")
        object.setValue(normalizedTheme(theme), forKey: "theme")
        object.setValue(content, forKey: "content")
        object.setValue(LocalImageStore.entryIdentifier(for: imageFileNames), forKey: "imageName")
        object.setValue(Int64(0), forKey: "reactionCount")
        object.setValue(Int64(0), forKey: "replyCount")
        object.setValue(now, forKey: "createdAt")
        object.setValue(now, forKey: "updatedAt")
        try context.save()
        return record(from: object)
    }

    func createSeedEntry(
        authorID: UUID,
        theme: String,
        content: String,
        imageName: String,
        reactionCount: Int64,
        replyCount: Int64,
        createdAt: Date
    ) throws -> EntryRecord {
        let object = NSEntityDescription.insertNewObject(forEntityName: "EntryEntity", into: context)
        object.setValue(UUID(), forKey: "id")
        object.setValue(authorID, forKey: "authorID")
        object.setValue(entryType(for: imageName).rawValue, forKey: "entryType")
        object.setValue(theme, forKey: "theme")
        object.setValue(content, forKey: "content")
        object.setValue(imageName, forKey: "imageName")
        object.setValue(reactionCount, forKey: "reactionCount")
        object.setValue(replyCount, forKey: "replyCount")
        object.setValue(createdAt, forKey: "createdAt")
        object.setValue(createdAt, forKey: "updatedAt")
        try context.save()
        return record(from: object)
    }

    private func blockedMemberIDs(for currentMemberID: UUID) throws -> [UUID] {
        let request = NSFetchRequest<NSManagedObject>(entityName: "MemberRelationEntity")
        request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
            NSPredicate(format: "sourceMemberID == %@", currentMemberID as CVarArg),
            NSPredicate(format: "type == %@", MemberRelationType.block.rawValue)
        ])
        return try context.fetch(request).compactMap {
            $0.value(forKey: "targetMemberID") as? UUID
        }
    }

    private func reactionObject(entryID: UUID, memberID: UUID) throws -> NSManagedObject? {
        let request = NSFetchRequest<NSManagedObject>(entityName: "EntryReactionEntity")
        request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
            NSPredicate(format: "entryID == %@", entryID as CVarArg),
            NSPredicate(format: "memberID == %@", memberID as CVarArg)
        ])
        request.fetchLimit = 1
        return try context.fetch(request).first
    }

    private func backfillLegacyEntryTypes() throws {
        let request = NSFetchRequest<NSManagedObject>(entityName: "EntryEntity")
        var hasChanges = false
        for object in try context.fetch(request) {
            let imageName = object.value(forKey: "imageName") as? String ?? ""
            let expectedType = entryType(for: imageName).rawValue
            if object.value(forKey: "entryType") as? String != expectedType {
                object.setValue(expectedType, forKey: "entryType")
                hasChanges = true
            }
        }
        if hasChanges {
            try context.save()
        }
    }

    private func entryType(for imageName: String) -> EntryType {
        LocalVideoStore.isVideoIdentifier(imageName) ? .video : .dynamic
    }

    private func validateAuthor(id authorID: UUID) throws {
        let request = NSFetchRequest<NSManagedObject>(entityName: "MemberEntity")
        request.predicate = NSPredicate(format: "id == %@", authorID as CVarArg)
        request.fetchLimit = 1
        guard try context.count(for: request) > 0 else {
            throw RepositoryError.authorNotFound
        }
    }

    private func normalizedTheme(_ theme: String) -> String {
        let value = theme.trimmingCharacters(in: .whitespacesAndNewlines)
        return value.isEmpty ? "Theme" : value
    }

    private func record(from object: NSManagedObject) -> EntryRecord {
        let imageName = object.value(forKey: "imageName") as? String ?? "photo"
        let storedType = (object.value(forKey: "entryType") as? String).flatMap(EntryType.init(rawValue:))
        return EntryRecord(
            id: object.value(forKey: "id") as? UUID ?? UUID(),
            authorID: object.value(forKey: "authorID") as? UUID ?? UUID(),
            type: storedType ?? entryType(for: imageName),
            theme: object.value(forKey: "theme") as? String ?? "Theme",
            content: object.value(forKey: "content") as? String ?? "",
            imageName: imageName,
            reactionCount: object.value(forKey: "reactionCount") as? Int64 ?? 0,
            replyCount: object.value(forKey: "replyCount") as? Int64 ?? 0,
            createdAt: object.value(forKey: "createdAt") as? Date ?? Date()
        )
    }

    enum RepositoryError: Error {
        case authorNotFound
        case entryNotFound
    }
}
