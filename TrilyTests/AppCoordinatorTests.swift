import UIKit
import XCTest
@testable import Trily

@MainActor
final class AppCoordinatorTests: XCTestCase {
    func testStartAssignsRootViewController() {
        let window = UIWindow(frame: .init(x: 0, y: 0, width: 390, height: 844))
        let stack = CoreDataStack(inMemory: true)
        let coordinator = AppCoordinator(window: window, coreDataStack: stack)

        coordinator.start()

        XCTAssertNotNil(window.rootViewController)
    }
}
