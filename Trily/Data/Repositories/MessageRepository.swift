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
}
