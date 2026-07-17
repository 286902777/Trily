import Foundation

struct MessageThreadRecord: Equatable {
    let id: UUID
    let participantAID: UUID
    let participantBID: UUID
    let lastMessageText: String
    let unreadCount: Int64
    let updatedAt: Date
}

struct MessageRecord: Equatable {
    let id: UUID
    let threadID: UUID
    let senderID: UUID
    let receiverID: UUID
    let text: String
    let isRead: Bool
    let createdAt: Date
}
