import CoreData
import Foundation

final class ReplyRepository {
    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext) {
        self.context = context
    }

    func fetchReplies(entryID: UUID, excludingAuthorIDs: Set<UUID> = []) throws -> [ReplyRecord] {
        let request = NSFetchRequest<NSManagedObject>(entityName: "ReplyEntity")
        request.predicate = replyPredicate(entryID: entryID, excludingAuthorIDs: excludingAuthorIDs)
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: true)]
        return try context.fetch(request).map(record(from:))
    }

    func replyCount(entryID: UUID, excludingAuthorIDs: Set<UUID> = []) throws -> Int {
        let request = NSFetchRequest<NSManagedObject>(entityName: "ReplyEntity")
        request.predicate = replyPredicate(entryID: entryID, excludingAuthorIDs: excludingAuthorIDs)
        return try context.count(for: request)
    }

    @discardableResult
    func createReply(entryID: UUID, authorID: UUID, content: String, createdAt: Date = Date()) throws -> ReplyRecord {
        let object = NSEntityDescription.insertNewObject(forEntityName: "ReplyEntity", into: context)
        object.setValue(UUID(), forKey: "id")
        object.setValue(entryID, forKey: "entryID")
        object.setValue(authorID, forKey: "authorID")
        object.setValue(content, forKey: "content")
        object.setValue(createdAt, forKey: "createdAt")
        try updateEntryReplyCount(entryID: entryID)
        try context.save()
        return record(from: object)
    }

    private func updateEntryReplyCount(entryID: UUID) throws {
        let request = NSFetchRequest<NSManagedObject>(entityName: "EntryEntity")
        request.predicate = NSPredicate(format: "id == %@", entryID as CVarArg)
        request.fetchLimit = 1
        guard let entry = try context.fetch(request).first else { return }

        let count = try replyCount(entryID: entryID)
        entry.setValue(Int64(count), forKey: "replyCount")
        entry.setValue(Date(), forKey: "updatedAt")
    }

    private func replyPredicate(entryID: UUID, excludingAuthorIDs: Set<UUID>) -> NSPredicate {
        var predicates = [NSPredicate(format: "entryID == %@", entryID as CVarArg)]
        if !excludingAuthorIDs.isEmpty {
            predicates.append(NSPredicate(format: "NOT (authorID IN %@)", Array(excludingAuthorIDs)))
        }
        return NSCompoundPredicate(andPredicateWithSubpredicates: predicates)
    }

    private func record(from object: NSManagedObject) -> ReplyRecord {
        ReplyRecord(
            id: object.value(forKey: "id") as? UUID ?? UUID(),
            entryID: object.value(forKey: "entryID") as? UUID ?? UUID(),
            authorID: object.value(forKey: "authorID") as? UUID ?? UUID(),
            content: object.value(forKey: "content") as? String ?? "",
            createdAt: object.value(forKey: "createdAt") as? Date ?? Date()
        )
    }
}
