import CoreData
import Foundation

final class MessageRepository {
    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext) {
        self.context = context
    }

    func seedMessagesIfNeeded(currentUserID: UUID) throws {
        guard try fetchThreads().isEmpty else { return }

        let otherUserID = UUID()
        let now = Date()
        let threadID = UUID()
        let thread = NSEntityDescription.insertNewObject(forEntityName: "MessageThreadEntity", into: context)
        thread.setValue(threadID, forKey: "id")
        thread.setValue(currentUserID, forKey: "participantAID")
        thread.setValue(otherUserID, forKey: "participantBID")
        thread.setValue("Welcome to Trily. Your message list is ready.", forKey: "lastMessageText")
        thread.setValue(Int64(1), forKey: "unreadCount")
        thread.setValue(now, forKey: "updatedAt")

        let message = NSEntityDescription.insertNewObject(forEntityName: "MessageEntity", into: context)
        message.setValue(UUID(), forKey: "id")
        message.setValue(threadID, forKey: "threadID")
        message.setValue(otherUserID, forKey: "senderID")
        message.setValue(currentUserID, forKey: "receiverID")
        message.setValue("Welcome to Trily. Your message list is ready.", forKey: "text")
        message.setValue(false, forKey: "isRead")
        message.setValue(now, forKey: "createdAt")

        try context.save()
    }

    func fetchThreads() throws -> [MessageThreadRecord] {
        let request = NSFetchRequest<NSManagedObject>(entityName: "MessageThreadEntity")
        request.sortDescriptors = [NSSortDescriptor(key: "updatedAt", ascending: false)]
        return try context.fetch(request).map(record(from:))
    }

    func fetchThreads(currentUserID: UUID) throws -> [MessageThreadRecord] {
        try consolidateDuplicateThreads(currentUserID: currentUserID)

        let request = NSFetchRequest<NSManagedObject>(entityName: "MessageThreadEntity")
        request.predicate = NSPredicate(
            format: "participantAID == %@ OR participantBID == %@",
            currentUserID as CVarArg,
            currentUserID as CVarArg
        )
        request.sortDescriptors = [NSSortDescriptor(key: "updatedAt", ascending: false)]
        return try context.fetch(request).map(record(from:))
    }

    func hasThreads() throws -> Bool {
        let request = NSFetchRequest<NSManagedObject>(entityName: "MessageThreadEntity")
        request.fetchLimit = 1
        return try context.count(for: request) > 0
    }

    func hasThreads(currentUserID: UUID) throws -> Bool {
        let request = NSFetchRequest<NSManagedObject>(entityName: "MessageThreadEntity")
        request.predicate = NSPredicate(
            format: "participantAID == %@ OR participantBID == %@",
            currentUserID as CVarArg,
            currentUserID as CVarArg
        )
        request.fetchLimit = 1
        return try context.count(for: request) > 0
    }

    func fetchMessages(threadID: UUID) throws -> [MessageRecord] {
        let request = NSFetchRequest<NSManagedObject>(entityName: "MessageEntity")
        request.predicate = NSPredicate(format: "threadID == %@", threadID as CVarArg)
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: true)]
        return try context.fetch(request).map(messageRecord(from:))
    }

    func findOrCreateThread(currentUserID: UUID, otherUserID: UUID) throws -> MessageThreadRecord {
        if let existing = try existingThread(
            participantAID: currentUserID,
            participantBID: otherUserID
        ) {
            return record(from: existing)
        }

        let object = NSEntityDescription.insertNewObject(
            forEntityName: "MessageThreadEntity",
            into: context
        )
        object.setValue(UUID(), forKey: "id")
        object.setValue(currentUserID, forKey: "participantAID")
        object.setValue(otherUserID, forKey: "participantBID")
        object.setValue("", forKey: "lastMessageText")
        object.setValue(Int64(0), forKey: "unreadCount")
        object.setValue(Date(), forKey: "updatedAt")
        try context.save()
        return record(from: object)
    }

    @discardableResult
    func sendMessage(threadID: UUID, senderID: UUID, receiverID: UUID, text: String) throws -> MessageRecord {
        let now = Date()
        let object = NSEntityDescription.insertNewObject(forEntityName: "MessageEntity", into: context)
        object.setValue(UUID(), forKey: "id")
        object.setValue(threadID, forKey: "threadID")
        object.setValue(senderID, forKey: "senderID")
        object.setValue(receiverID, forKey: "receiverID")
        object.setValue(text, forKey: "text")
        object.setValue(true, forKey: "isRead")
        object.setValue(now, forKey: "createdAt")

        let request = NSFetchRequest<NSManagedObject>(entityName: "MessageThreadEntity")
        request.predicate = NSPredicate(format: "id == %@", threadID as CVarArg)
        request.fetchLimit = 1
        if let thread = try context.fetch(request).first {
            thread.setValue(text, forKey: "lastMessageText")
            thread.setValue(now, forKey: "updatedAt")
        }
        try context.save()
        return messageRecord(from: object)
    }

    func markThreadRead(threadID: UUID, currentUserID: UUID) throws {
        let messageRequest = NSFetchRequest<NSManagedObject>(entityName: "MessageEntity")
        messageRequest.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
            NSPredicate(format: "threadID == %@", threadID as CVarArg),
            NSPredicate(format: "receiverID == %@", currentUserID as CVarArg),
            NSPredicate(format: "isRead == NO")
        ])
        try context.fetch(messageRequest).forEach { $0.setValue(true, forKey: "isRead") }

        let threadRequest = NSFetchRequest<NSManagedObject>(entityName: "MessageThreadEntity")
        threadRequest.predicate = NSPredicate(format: "id == %@", threadID as CVarArg)
        threadRequest.fetchLimit = 1
        try context.fetch(threadRequest).first?.setValue(Int64(0), forKey: "unreadCount")
        try context.save()
    }

    func createSeedThread(
        participantAID: UUID,
        participantBID: UUID,
        messages: [SeedMessage]
    ) throws {
        guard let lastMessage = messages.last else { return }
        guard try existingThread(participantAID: participantAID, participantBID: participantBID) == nil else {
            return
        }

        let threadID = UUID()
        let thread = NSEntityDescription.insertNewObject(forEntityName: "MessageThreadEntity", into: context)
        thread.setValue(threadID, forKey: "id")
        thread.setValue(participantAID, forKey: "participantAID")
        thread.setValue(participantBID, forKey: "participantBID")
        thread.setValue(lastMessage.text, forKey: "lastMessageText")
        thread.setValue(Int64(messages.filter { !$0.isRead && $0.receiverID == participantAID }.count), forKey: "unreadCount")
        thread.setValue(lastMessage.createdAt, forKey: "updatedAt")

        for message in messages {
            let object = NSEntityDescription.insertNewObject(forEntityName: "MessageEntity", into: context)
            object.setValue(UUID(), forKey: "id")
            object.setValue(threadID, forKey: "threadID")
            object.setValue(message.senderID, forKey: "senderID")
            object.setValue(message.receiverID, forKey: "receiverID")
            object.setValue(message.text, forKey: "text")
            object.setValue(message.isRead, forKey: "isRead")
            object.setValue(message.createdAt, forKey: "createdAt")
        }

        try context.save()
    }

    private func existingThread(participantAID: UUID, participantBID: UUID) throws -> NSManagedObject? {
        let request = NSFetchRequest<NSManagedObject>(entityName: "MessageThreadEntity")
        request.predicate = NSCompoundPredicate(orPredicateWithSubpredicates: [
            NSCompoundPredicate(andPredicateWithSubpredicates: [
                NSPredicate(format: "participantAID == %@", participantAID as CVarArg),
                NSPredicate(format: "participantBID == %@", participantBID as CVarArg)
            ]),
            NSCompoundPredicate(andPredicateWithSubpredicates: [
                NSPredicate(format: "participantAID == %@", participantBID as CVarArg),
                NSPredicate(format: "participantBID == %@", participantAID as CVarArg)
            ])
        ])
        request.sortDescriptors = [NSSortDescriptor(key: "updatedAt", ascending: false)]
        request.fetchLimit = 1
        return try context.fetch(request).first
    }

    private func consolidateDuplicateThreads(currentUserID: UUID) throws {
        let request = NSFetchRequest<NSManagedObject>(entityName: "MessageThreadEntity")
        request.predicate = NSPredicate(
            format: "participantAID == %@ OR participantBID == %@",
            currentUserID as CVarArg,
            currentUserID as CVarArg
        )
        request.sortDescriptors = [NSSortDescriptor(key: "updatedAt", ascending: false)]

        var latestThreadByUserID: [UUID: NSManagedObject] = [:]
        var hasChanges = false

        for thread in try context.fetch(request) {
            guard let participantAID = thread.value(forKey: "participantAID") as? UUID,
                  let participantBID = thread.value(forKey: "participantBID") as? UUID else {
                continue
            }
            let otherUserID = participantAID == currentUserID ? participantBID : participantAID
            guard otherUserID != currentUserID else { continue }

            guard let latestThread = latestThreadByUserID[otherUserID] else {
                latestThreadByUserID[otherUserID] = thread
                continue
            }
            guard let duplicateThreadID = thread.value(forKey: "id") as? UUID,
                  let latestThreadID = latestThread.value(forKey: "id") as? UUID else {
                continue
            }

            let messageRequest = NSFetchRequest<NSManagedObject>(entityName: "MessageEntity")
            messageRequest.predicate = NSPredicate(format: "threadID == %@", duplicateThreadID as CVarArg)
            for message in try context.fetch(messageRequest) {
                message.setValue(latestThreadID, forKey: "threadID")
            }

            let latestUnreadCount = latestThread.value(forKey: "unreadCount") as? Int64 ?? 0
            let duplicateUnreadCount = thread.value(forKey: "unreadCount") as? Int64 ?? 0
            latestThread.setValue(latestUnreadCount + duplicateUnreadCount, forKey: "unreadCount")
            context.delete(thread)
            hasChanges = true
        }

        if hasChanges {
            try context.save()
        }
    }

    private func record(from object: NSManagedObject) -> MessageThreadRecord {
        MessageThreadRecord(
            id: object.value(forKey: "id") as? UUID ?? UUID(),
            participantAID: object.value(forKey: "participantAID") as? UUID ?? UUID(),
            participantBID: object.value(forKey: "participantBID") as? UUID ?? UUID(),
            lastMessageText: object.value(forKey: "lastMessageText") as? String ?? "",
            unreadCount: object.value(forKey: "unreadCount") as? Int64 ?? 0,
            updatedAt: object.value(forKey: "updatedAt") as? Date ?? Date()
        )
    }

    private func messageRecord(from object: NSManagedObject) -> MessageRecord {
        MessageRecord(
            id: object.value(forKey: "id") as? UUID ?? UUID(),
            threadID: object.value(forKey: "threadID") as? UUID ?? UUID(),
            senderID: object.value(forKey: "senderID") as? UUID ?? UUID(),
            receiverID: object.value(forKey: "receiverID") as? UUID ?? UUID(),
            text: object.value(forKey: "text") as? String ?? "",
            isRead: object.value(forKey: "isRead") as? Bool ?? false,
            createdAt: object.value(forKey: "createdAt") as? Date ?? Date()
        )
    }

    struct SeedMessage {
        let senderID: UUID
        let receiverID: UUID
        let text: String
        let isRead: Bool
        let createdAt: Date
    }
}
