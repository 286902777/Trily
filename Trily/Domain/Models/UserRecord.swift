import Foundation

struct UserRecord: Equatable {
    let id: UUID
    let account: String
    let displayName: String
    let avatarName: String
    let bio: String
    let isGuest: Bool
}

struct UserProfileStats: Equatable {
    let followingCount: Int
    let followerCount: Int
    let blockedCount: Int
}

enum UserRelationType: String {
    case follow
    case block
}
