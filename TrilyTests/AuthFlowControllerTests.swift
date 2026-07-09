import UIKit
import XCTest
@testable import Trily

@MainActor
final class AuthFlowControllerTests: XCTestCase {
    func testPushAndPopMaintainCustomStack() {
        let stack = CoreDataStack(inMemory: true)
        let userRepository = UserRepository(context: stack.viewContext)
        let flow = AuthFlowController(
            authService: AuthService(userRepository: userRepository),
            userRepository: userRepository
        )
        let first = UIViewController()
        let second = UIViewController()

        flow.setRoot(first)
        flow.push(second)
        flow.pop()

        XCTAssertEqual(flow.visibleViewController, first)
    }
}
