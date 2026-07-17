import Foundation

struct ReplyRecord: Hashable, Sendable {
    let id: UUID
    let entryID: UUID
    let authorID: UUID
    let content: String
    let createdAt: Date
}
