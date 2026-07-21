import CoreData
import Foundation

final class NoteRepository {
    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext) {
        self.context = context
    }

    func seedNotesIfNeeded(currentMemberID: UUID) throws {
        guard try fetchThreads().isEmpty else { return }

        let otherMemberID = UUID()
        let now = Date()
        let threadID = UUID()
        let thread = NSEntityDescription.insertNewObject(forEntityName: "NoteThreadEntity", into: context)
        thread.setValue(threadID, forKey: "id")
        thread.setValue(currentMemberID, forKey: "participantAID")
        thread.setValue(otherMemberID, forKey: "participantBID")
        thread.setValue("Welcome to Trily. Your note list is ready.", forKey: "lastNoteText")
        thread.setValue(Int64(1), forKey: "unreadCount")
        thread.setValue(now, forKey: "updatedAt")

        let note = NSEntityDescription.insertNewObject(forEntityName: "NoteEntity", into: context)
        note.setValue(UUID(), forKey: "id")
        note.setValue(threadID, forKey: "threadID")
        note.setValue(otherMemberID, forKey: "senderID")
        note.setValue(currentMemberID, forKey: "receiverID")
        note.setValue("Welcome to Trily. Your note list is ready.", forKey: "text")
        note.setValue(false, forKey: "isRead")
        note.setValue(now, forKey: "createdAt")

        try context.save()
    }

    func fetchThreads() throws -> [NoteThreadRecord] {
        let request = NSFetchRequest<NSManagedObject>(entityName: "NoteThreadEntity")
        request.sortDescriptors = [NSSortDescriptor(key: "updatedAt", ascending: false)]
        return try context.fetch(request).map(record(from:))
    }

    func fetchThreads(currentMemberID: UUID) throws -> [NoteThreadRecord] {
        try consolidateDuplicateThreads(currentMemberID: currentMemberID)

        let request = NSFetchRequest<NSManagedObject>(entityName: "NoteThreadEntity")
        request.predicate = NSPredicate(
            format: "participantAID == %@ OR participantBID == %@",
            currentMemberID as CVarArg,
            currentMemberID as CVarArg
        )
        request.sortDescriptors = [NSSortDescriptor(key: "updatedAt", ascending: false)]
        return try context.fetch(request).map(record(from:))
    }

    func hasThreads() throws -> Bool {
        let request = NSFetchRequest<NSManagedObject>(entityName: "NoteThreadEntity")
        request.fetchLimit = 1
        return try context.count(for: request) > 0
    }

    func hasThreads(currentMemberID: UUID) throws -> Bool {
        let request = NSFetchRequest<NSManagedObject>(entityName: "NoteThreadEntity")
        request.predicate = NSPredicate(
            format: "participantAID == %@ OR participantBID == %@",
            currentMemberID as CVarArg,
            currentMemberID as CVarArg
        )
        request.fetchLimit = 1
        return try context.count(for: request) > 0
    }

    func fetchNotes(threadID: UUID) throws -> [NoteRecord] {
        let request = NSFetchRequest<NSManagedObject>(entityName: "NoteEntity")
        request.predicate = NSPredicate(format: "threadID == %@", threadID as CVarArg)
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: true)]
        return try context.fetch(request).map(noteRecord(from:))
    }

    func findOrCreateThread(currentMemberID: UUID, otherMemberID: UUID) throws -> NoteThreadRecord {
        if let existing = try existingThread(
            participantAID: currentMemberID,
            participantBID: otherMemberID
        ) {
            return record(from: existing)
        }

        let object = NSEntityDescription.insertNewObject(
            forEntityName: "NoteThreadEntity",
            into: context
        )
        object.setValue(UUID(), forKey: "id")
        object.setValue(currentMemberID, forKey: "participantAID")
        object.setValue(otherMemberID, forKey: "participantBID")
        object.setValue("", forKey: "lastNoteText")
        object.setValue(Int64(0), forKey: "unreadCount")
        object.setValue(Date(), forKey: "updatedAt")
        try context.save()
        return record(from: object)
    }

    @discardableResult
    func sendNote(threadID: UUID, senderID: UUID, receiverID: UUID, text: String) throws -> NoteRecord {
        try saveNote(
            threadID: threadID,
            senderID: senderID,
            receiverID: receiverID,
            text: text,
            imageName: nil
        )
    }

    @discardableResult
    func sendImage(threadID: UUID, senderID: UUID, receiverID: UUID, imageName: String) throws -> NoteRecord {
        try saveNote(
            threadID: threadID,
            senderID: senderID,
            receiverID: receiverID,
            text: "[image]",
            imageName: imageName
        )
    }

    private func saveNote(
        threadID: UUID,
        senderID: UUID,
        receiverID: UUID,
        text: String,
        imageName: String?
    ) throws -> NoteRecord {
        let now = Date()
        let object = NSEntityDescription.insertNewObject(forEntityName: "NoteEntity", into: context)
        object.setValue(UUID(), forKey: "id")
        object.setValue(threadID, forKey: "threadID")
        object.setValue(senderID, forKey: "senderID")
        object.setValue(receiverID, forKey: "receiverID")
        object.setValue(text, forKey: "text")
        object.setValue(imageName, forKey: "imageName")
        object.setValue(true, forKey: "isRead")
        object.setValue(now, forKey: "createdAt")

        let request = NSFetchRequest<NSManagedObject>(entityName: "NoteThreadEntity")
        request.predicate = NSPredicate(format: "id == %@", threadID as CVarArg)
        request.fetchLimit = 1
        if let thread = try context.fetch(request).first {
            thread.setValue(text, forKey: "lastNoteText")
            thread.setValue(now, forKey: "updatedAt")
        }
        try context.save()
        return noteRecord(from: object)
    }

    func markThreadRead(threadID: UUID, currentMemberID: UUID) throws {
        let noteRequest = NSFetchRequest<NSManagedObject>(entityName: "NoteEntity")
        noteRequest.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
            NSPredicate(format: "threadID == %@", threadID as CVarArg),
            NSPredicate(format: "receiverID == %@", currentMemberID as CVarArg),
            NSPredicate(format: "isRead == NO")
        ])
        try context.fetch(noteRequest).forEach { $0.setValue(true, forKey: "isRead") }

        let threadRequest = NSFetchRequest<NSManagedObject>(entityName: "NoteThreadEntity")
        threadRequest.predicate = NSPredicate(format: "id == %@", threadID as CVarArg)
        threadRequest.fetchLimit = 1
        try context.fetch(threadRequest).first?.setValue(Int64(0), forKey: "unreadCount")
        try context.save()
    }

    func createSeedThread(
        participantAID: UUID,
        participantBID: UUID,
        notes: [SeedNote]
    ) throws {
        guard let lastNote = notes.last else { return }
        guard try existingThread(participantAID: participantAID, participantBID: participantBID) == nil else {
            return
        }

        let threadID = UUID()
        let thread = NSEntityDescription.insertNewObject(forEntityName: "NoteThreadEntity", into: context)
        thread.setValue(threadID, forKey: "id")
        thread.setValue(participantAID, forKey: "participantAID")
        thread.setValue(participantBID, forKey: "participantBID")
        thread.setValue(lastNote.text, forKey: "lastNoteText")
        thread.setValue(Int64(notes.filter { !$0.isRead && $0.receiverID == participantAID }.count), forKey: "unreadCount")
        thread.setValue(lastNote.createdAt, forKey: "updatedAt")

        for note in notes {
            let object = NSEntityDescription.insertNewObject(forEntityName: "NoteEntity", into: context)
            object.setValue(UUID(), forKey: "id")
            object.setValue(threadID, forKey: "threadID")
            object.setValue(note.senderID, forKey: "senderID")
            object.setValue(note.receiverID, forKey: "receiverID")
            object.setValue(note.text, forKey: "text")
            object.setValue(note.isRead, forKey: "isRead")
            object.setValue(note.createdAt, forKey: "createdAt")
        }

        try context.save()
    }

    private func existingThread(participantAID: UUID, participantBID: UUID) throws -> NSManagedObject? {
        let request = NSFetchRequest<NSManagedObject>(entityName: "NoteThreadEntity")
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

    private func consolidateDuplicateThreads(currentMemberID: UUID) throws {
        let request = NSFetchRequest<NSManagedObject>(entityName: "NoteThreadEntity")
        request.predicate = NSPredicate(
            format: "participantAID == %@ OR participantBID == %@",
            currentMemberID as CVarArg,
            currentMemberID as CVarArg
        )
        request.sortDescriptors = [NSSortDescriptor(key: "updatedAt", ascending: false)]

        var latestThreadByMemberID: [UUID: NSManagedObject] = [:]
        var hasChanges = false

        for thread in try context.fetch(request) {
            guard let participantAID = thread.value(forKey: "participantAID") as? UUID,
                  let participantBID = thread.value(forKey: "participantBID") as? UUID else {
                continue
            }
            let otherMemberID = participantAID == currentMemberID ? participantBID : participantAID
            guard otherMemberID != currentMemberID else { continue }

            guard let latestThread = latestThreadByMemberID[otherMemberID] else {
                latestThreadByMemberID[otherMemberID] = thread
                continue
            }
            guard let duplicateThreadID = thread.value(forKey: "id") as? UUID,
                  let latestThreadID = latestThread.value(forKey: "id") as? UUID else {
                continue
            }

            let noteRequest = NSFetchRequest<NSManagedObject>(entityName: "NoteEntity")
            noteRequest.predicate = NSPredicate(format: "threadID == %@", duplicateThreadID as CVarArg)
            for note in try context.fetch(noteRequest) {
                note.setValue(latestThreadID, forKey: "threadID")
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

    private func record(from object: NSManagedObject) -> NoteThreadRecord {
        NoteThreadRecord(
            id: object.value(forKey: "id") as? UUID ?? UUID(),
            participantAID: object.value(forKey: "participantAID") as? UUID ?? UUID(),
            participantBID: object.value(forKey: "participantBID") as? UUID ?? UUID(),
            lastNoteText: object.value(forKey: "lastNoteText") as? String ?? "",
            unreadCount: object.value(forKey: "unreadCount") as? Int64 ?? 0,
            updatedAt: object.value(forKey: "updatedAt") as? Date ?? Date()
        )
    }

    private func noteRecord(from object: NSManagedObject) -> NoteRecord {
        NoteRecord(
            id: object.value(forKey: "id") as? UUID ?? UUID(),
            threadID: object.value(forKey: "threadID") as? UUID ?? UUID(),
            senderID: object.value(forKey: "senderID") as? UUID ?? UUID(),
            receiverID: object.value(forKey: "receiverID") as? UUID ?? UUID(),
            text: object.value(forKey: "text") as? String ?? "",
            imageName: object.value(forKey: "imageName") as? String ?? "",
            isRead: object.value(forKey: "isRead") as? Bool ?? false,
            createdAt: object.value(forKey: "createdAt") as? Date ?? Date()
        )
    }

    struct SeedNote {
        let senderID: UUID
        let receiverID: UUID
        let text: String
        let isRead: Bool
        let createdAt: Date
    }
}
