import Foundation

struct NoteThreadRecord: Equatable {
    let id: UUID
    let participantAID: UUID
    let participantBID: UUID
    let lastNoteText: String
    let unreadCount: Int64
    let updatedAt: Date
}

struct NoteRecord: Equatable {
    let id: UUID
    let threadID: UUID
    let senderID: UUID
    let receiverID: UUID
    let text: String
    let imageName: String
    let isRead: Bool
    let createdAt: Date
}
