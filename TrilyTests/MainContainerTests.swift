import UIKit
import XCTest
@testable import Trily

@MainActor
final class MainContainerTests: XCTestCase {
    func testSelectTabUpdatesSelectedTab() throws {
        let stack = CoreDataStack(inMemory: true)
        let userRepository = UserRepository(context: stack.viewContext)
        let user = try userRepository.createUser(account: "main", passwordHash: "1", displayName: "Main", isGuest: false)
        let session = AppSession()
        session.currentUser = user
        let container = MainContainerViewController(
            session: session,
            userRepository: userRepository,
            postRepository: PostRepository(context: stack.viewContext),
            messageRepository: MessageRepository(context: stack.viewContext)
        )

        container.loadViewIfNeeded()
        container.select(tab: .messages)

        XCTAssertEqual(container.selectedTab, .messages)
    }
}
