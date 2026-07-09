import XCTest
@testable import Trily

final class AuthServiceTests: XCTestCase {
    func testRegisterThenLoginReturnsSameUser() throws {
        let stack = CoreDataStack(inMemory: true)
        let repository = UserRepository(context: stack.viewContext)
        let service = AuthService(userRepository: repository)

        let registered = try service.register(account: "amy@example.com", password: "secret")
        let loggedIn = try service.login(account: "amy@example.com", password: "secret")

        XCTAssertEqual(loggedIn.id, registered.id)
        XCTAssertEqual(loggedIn.account, "amy@example.com")
        XCTAssertFalse(loggedIn.isGuest)
    }

    func testDuplicateRegisterThrowsAccountExists() throws {
        let stack = CoreDataStack(inMemory: true)
        let repository = UserRepository(context: stack.viewContext)
        let service = AuthService(userRepository: repository)

        _ = try service.register(account: "amy@example.com", password: "secret")

        XCTAssertThrowsError(try service.register(account: "amy@example.com", password: "secret")) { error in
            XCTAssertEqual(error as? AuthService.AuthError, .accountAlreadyExists)
        }
    }

    func testGuestLoginCreatesGuestUser() throws {
        let stack = CoreDataStack(inMemory: true)
        let repository = UserRepository(context: stack.viewContext)
        let service = AuthService(userRepository: repository)

        let guest = try service.continueAsGuest()

        XCTAssertTrue(guest.isGuest)
        XCTAssertTrue(guest.displayName.contains("游客"))
    }
}
