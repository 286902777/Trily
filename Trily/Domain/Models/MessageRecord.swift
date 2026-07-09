import Foundation

struct MessageThreadRecord: Equatable {
    let id: UUID
    let participantAID: UUID
    let participantBID: UUID
    let lastMessageText: String
    let unreadCount: Int64
    let updatedAt: Date
}
