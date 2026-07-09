import XCTest
@testable import Trily

final class UserRepositoryTests: XCTestCase {
    func testProfileStatsCountFollowingFollowersAndBlockedUsers() throws {
        let stack = CoreDataStack(inMemory: true)
        let repository = UserRepository(context: stack.viewContext)
        let currentUser = try repository.createUser(account: "a", passwordHash: "1", displayName: "A", isGuest: false)
        let followed = try repository.createUser(account: "b", passwordHash: "1", displayName: "B", isGuest: false)
        let follower = try repository.createUser(account: "c", passwordHash: "1", displayName: "C", isGuest: false)
        let blocked = try repository.createUser(account: "d", passwordHash: "1", displayName: "D", isGuest: false)

        try repository.createRelation(from: currentUser.id, to: followed.id, type: .follow)
        try repository.createRelation(from: follower.id, to: currentUser.id, type: .follow)
        try repository.createRelation(from: currentUser.id, to: blocked.id, type: .block)

        let stats = try repository.profileStats(for: currentUser.id)

        XCTAssertEqual(stats.followingCount, 1)
        XCTAssertEqual(stats.followerCount, 1)
        XCTAssertEqual(stats.blockedCount, 1)
    }
}
