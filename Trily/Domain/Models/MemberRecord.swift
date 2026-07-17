import Foundation

struct MemberRecord: Equatable {
    let id: UUID
    let account: String
    let email: String
    let displayName: String
    let avatarName: String
    let bio: String
    let birthday: String
    let location: String
    let gender: String
    let isGuest: Bool
}

struct MemberProfileStats: Equatable {
    let connectedCount: Int
    let connectorCount: Int
    let blockedCount: Int
}

enum MemberRelationType: String {
    case connect
    case block
}
