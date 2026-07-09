import Foundation

struct PostRecord: Equatable {
    let id: UUID
    let authorID: UUID
    let content: String
    let imageName: String
    let likeCount: Int64
    let commentCount: Int64
    let createdAt: Date
}
