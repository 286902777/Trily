import Foundation

enum EntryType: String, Hashable, Sendable {
    case dynamic
    case video
}

struct EntryRecord: Hashable, Sendable {
    let id: UUID
    let authorID: UUID
    let type: EntryType
    let theme: String
    let content: String
    let imageName: String
    let reactionCount: Int64
    let replyCount: Int64
    let createdAt: Date
}

struct EntryReactionState: Equatable, Sendable {
    let entryID: UUID
    let memberID: UUID
    let isReacted: Bool
    let reactionCount: Int64
}
