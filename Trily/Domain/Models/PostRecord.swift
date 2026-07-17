import Foundation

enum PostType: String, Hashable, Sendable {
    case dynamic
    case video
}

struct PostRecord: Hashable, Sendable {
    let id: UUID
    let authorID: UUID
    let type: PostType
    let theme: String
    let content: String
    let imageName: String
    let likeCount: Int64
    let commentCount: Int64
    let createdAt: Date
}

struct PostLikeState: Equatable, Sendable {
    let postID: UUID
    let userID: UUID
    let isLiked: Bool
    let likeCount: Int64
}
