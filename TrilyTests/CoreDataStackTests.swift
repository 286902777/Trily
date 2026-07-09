import CoreData
import XCTest
@testable import Trily

final class CoreDataStackTests: XCTestCase {
    func testInMemoryStackLoadsExpectedEntities() throws {
        let stack = CoreDataStack(inMemory: true)
        let entities = stack.viewContext.persistentStoreCoordinator?.managedObjectModel.entitiesByName

        XCTAssertNotNil(entities?["UserEntity"])
        XCTAssertNotNil(entities?["UserRelationEntity"])
        XCTAssertNotNil(entities?["PostEntity"])
        XCTAssertNotNil(entities?["MessageThreadEntity"])
        XCTAssertNotNil(entities?["MessageEntity"])
    }
}
