# Auth Main Core Data Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build Trily's pure-code authentication flow, Core Data local database, custom navigation container, and custom four-tab main interface.

**Architecture:** `SceneDelegate` creates `AppCoordinator`, which switches between a custom auth flow container and a custom main container. Data access goes through `CoreDataStack`, repositories, and services so UIKit screens never manipulate `NSManagedObjectContext` directly. The business UI uses custom container controllers and custom views instead of `UITabBarController` and `UINavigationController`.

**Tech Stack:** Swift 5, UIKit, Core Data, XCTest, Auto Layout, SF Symbols.

## Global Constraints

- Build all business UI with pure-code UIKit.
- Do not use `UITabBarController` as the business main container.
- Do not use `UINavigationController` as the business navigation container.
- Remove the business entry dependency on `Main.storyboard`; create the window and root controller in `SceneDelegate`.
- Use Core Data for the main data entities: users, user relationships, posts, message threads, and messages.
- Do not restrict guest permissions in this pass; guests can enter the main interface and permissions can be refined later.
- Do not connect a real backend, SMS, email, or third-party login in this pass.
- Do not add another dependency manager in this pass.
- Keep `LaunchScreen.storyboard` as the system launch screen and do not put business UI there.
- Do not submit `xcuserdata/`, `*.xcuserstate`, or DerivedData.
- Do not modify the bundle identifier, signing settings, deployment target, or supported-device range.

---

## File Structure

- `Trily/App/AppCoordinator.swift`: owns root flow switching.
- `Trily/App/AppSession.swift`: stores current signed-in user record.
- `Trily/Data/CoreDataStack.swift`: owns `NSPersistentContainer`.
- `Trily/Data/TrilyDataModel.xcdatamodeld/TrilyDataModel.xcdatamodel/contents`: Core Data entity schema.
- `Trily/Data/Repositories/UserRepository.swift`: user and relation CRUD.
- `Trily/Data/Repositories/PostRepository.swift`: feed data reads and seed posts.
- `Trily/Data/Repositories/MessageRepository.swift`: message thread reads and seed messages.
- `Trily/Domain/Models/UserRecord.swift`: app-facing user value type.
- `Trily/Domain/Models/PostRecord.swift`: app-facing post value type.
- `Trily/Domain/Models/MessageRecord.swift`: app-facing message value types.
- `Trily/Domain/Services/AuthService.swift`: login, register, guest login.
- `Trily/UI/Shared/AppNavigationBar.swift`: custom navigation bar view.
- `Trily/UI/Shared/FormControls.swift`: common buttons, labels, text fields, alert helper.
- `Trily/UI/Auth/AuthFlowController.swift`: custom auth navigation stack.
- `Trily/UI/Auth/LoginViewController.swift`: login and guest entry.
- `Trily/UI/Auth/RegisterViewController.swift`: registration.
- `Trily/UI/Auth/ForgotPasswordViewController.swift`: local reset prompt.
- `Trily/UI/ProfileSetup/ProfileSetupViewController.swift`: profile completion.
- `Trily/UI/Main/MainContainerViewController.swift`: custom tab container.
- `Trily/UI/Main/MainTabBarView.swift`: custom bottom tab bar.
- `Trily/UI/Main/HomeViewController.swift`: home tab.
- `Trily/UI/Main/FeedViewController.swift`: feed tab.
- `Trily/UI/Main/MessageListViewController.swift`: messages tab.
- `Trily/UI/Main/ProfileViewController.swift`: profile tab.
- `Trily/SceneDelegate.swift`: creates window and coordinator.
- `Trily/Info.plist`: removes scene storyboard entry.
- `Trily.xcodeproj/project.pbxproj`: removes main storyboard build setting and adds test target when needed.
- `TrilyTests/AuthServiceTests.swift`: verifies auth service behavior with an in-memory Core Data stack.
- `TrilyTests/UserRepositoryTests.swift`: verifies user relation counts.

## Task 1: Add Core Data Schema And Test Harness

**Files:**
- Create: `Trily/Data/TrilyDataModel.xcdatamodeld/TrilyDataModel.xcdatamodel/contents`
- Create: `Trily/Data/CoreDataStack.swift`
- Create: `TrilyTests/CoreDataStackTests.swift`
- Modify: `Trily.xcodeproj/project.pbxproj`

**Interfaces:**
- Produces: `final class CoreDataStack`
- Produces: `CoreDataStack.init(inMemory: Bool = false)`
- Produces: `var viewContext: NSManagedObjectContext`
- Produces: Core Data entities named `UserEntity`, `UserRelationEntity`, `PostEntity`, `MessageThreadEntity`, `MessageEntity`

- [ ] **Step 1: Write the failing Core Data stack test**

Create `TrilyTests/CoreDataStackTests.swift`:

```swift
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
```

- [ ] **Step 2: Run test to verify it fails**

Run:

```sh
xcodebuild test -project Trily.xcodeproj -scheme Trily -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData
```

Expected: FAIL because `TrilyTests` and `CoreDataStack` do not exist yet, or because the scheme has no test bundle before the project file update.

- [ ] **Step 3: Add the XCTest target**

Modify `Trily.xcodeproj/project.pbxproj` by adding a `TrilyTests` native target with product type `com.apple.product-type.bundle.unit-test`, product `TrilyTests.xctest`, a file system synchronized root group at path `TrilyTests`, `TEST_HOST = "$(BUILT_PRODUCTS_DIR)/Trily.app/$(BUNDLE_EXECUTABLE_FOLDER_PATH)/Trily"`, `BUNDLE_LOADER = "$(TEST_HOST)"`, `GENERATE_INFOPLIST_FILE = YES`, `SWIFT_VERSION = 5.0`, and the same deployment target as the app. Add the test target to the project `targets` array and add the product to the `Products` group.

- [ ] **Step 4: Add the Core Data model**

Create `Trily/Data/TrilyDataModel.xcdatamodeld/TrilyDataModel.xcdatamodel/contents` with entities and attributes:

```xml
<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<model type="com.apple.IDECoreDataModeler.DataModel" documentVersion="1.0" lastSavedToolsVersion="22600" systemVersion="24A335" minimumToolsVersion="Automatic" sourceLanguage="Swift" userDefinedModelVersionIdentifier="">
    <entity name="UserEntity" representedClassName="UserEntity" syncable="YES" codeGenerationType="class">
        <attribute name="account" optional="YES" attributeType="String"/>
        <attribute name="avatarName" optional="YES" attributeType="String"/>
        <attribute name="bio" optional="YES" attributeType="String"/>
        <attribute name="createdAt" optional="YES" attributeType="Date" usesScalarValueType="NO"/>
        <attribute name="displayName" optional="YES" attributeType="String"/>
        <attribute name="id" optional="NO" attributeType="UUID" usesScalarValueType="NO"/>
        <attribute name="isGuest" optional="NO" attributeType="Boolean" defaultValueString="NO" usesScalarValueType="YES"/>
        <attribute name="passwordHash" optional="YES" attributeType="String"/>
        <attribute name="updatedAt" optional="YES" attributeType="Date" usesScalarValueType="NO"/>
    </entity>
    <entity name="UserRelationEntity" representedClassName="UserRelationEntity" syncable="YES" codeGenerationType="class">
        <attribute name="createdAt" optional="YES" attributeType="Date" usesScalarValueType="NO"/>
        <attribute name="id" optional="NO" attributeType="UUID" usesScalarValueType="NO"/>
        <attribute name="sourceUserID" optional="NO" attributeType="UUID" usesScalarValueType="NO"/>
        <attribute name="targetUserID" optional="NO" attributeType="UUID" usesScalarValueType="NO"/>
        <attribute name="type" optional="NO" attributeType="String"/>
    </entity>
    <entity name="PostEntity" representedClassName="PostEntity" syncable="YES" codeGenerationType="class">
        <attribute name="authorID" optional="NO" attributeType="UUID" usesScalarValueType="NO"/>
        <attribute name="commentCount" optional="NO" attributeType="Integer 64" defaultValueString="0" usesScalarValueType="YES"/>
        <attribute name="content" optional="NO" attributeType="String"/>
        <attribute name="createdAt" optional="YES" attributeType="Date" usesScalarValueType="NO"/>
        <attribute name="id" optional="NO" attributeType="UUID" usesScalarValueType="NO"/>
        <attribute name="imageName" optional="YES" attributeType="String"/>
        <attribute name="likeCount" optional="NO" attributeType="Integer 64" defaultValueString="0" usesScalarValueType="YES"/>
        <attribute name="updatedAt" optional="YES" attributeType="Date" usesScalarValueType="NO"/>
    </entity>
    <entity name="MessageThreadEntity" representedClassName="MessageThreadEntity" syncable="YES" codeGenerationType="class">
        <attribute name="id" optional="NO" attributeType="UUID" usesScalarValueType="NO"/>
        <attribute name="lastMessageText" optional="YES" attributeType="String"/>
        <attribute name="participantAID" optional="NO" attributeType="UUID" usesScalarValueType="NO"/>
        <attribute name="participantBID" optional="NO" attributeType="UUID" usesScalarValueType="NO"/>
        <attribute name="unreadCount" optional="NO" attributeType="Integer 64" defaultValueString="0" usesScalarValueType="YES"/>
        <attribute name="updatedAt" optional="YES" attributeType="Date" usesScalarValueType="NO"/>
    </entity>
    <entity name="MessageEntity" representedClassName="MessageEntity" syncable="YES" codeGenerationType="class">
        <attribute name="createdAt" optional="YES" attributeType="Date" usesScalarValueType="NO"/>
        <attribute name="id" optional="NO" attributeType="UUID" usesScalarValueType="NO"/>
        <attribute name="isRead" optional="NO" attributeType="Boolean" defaultValueString="NO" usesScalarValueType="YES"/>
        <attribute name="receiverID" optional="NO" attributeType="UUID" usesScalarValueType="NO"/>
        <attribute name="senderID" optional="NO" attributeType="UUID" usesScalarValueType="NO"/>
        <attribute name="text" optional="NO" attributeType="String"/>
        <attribute name="threadID" optional="NO" attributeType="UUID" usesScalarValueType="NO"/>
    </entity>
</model>
```

- [ ] **Step 5: Implement `CoreDataStack`**

Create `Trily/Data/CoreDataStack.swift`:

```swift
import CoreData
import Foundation

final class CoreDataStack {
    let container: NSPersistentContainer

    var viewContext: NSManagedObjectContext {
        container.viewContext
    }

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "TrilyDataModel")

        if inMemory {
            let description = NSPersistentStoreDescription()
            description.type = NSInMemoryStoreType
            description.url = URL(fileURLWithPath: "/dev/null")
            container.persistentStoreDescriptions = [description]
        }

        container.loadPersistentStores { _, error in
            if let error {
                fatalError("Core Data store failed to load: \(error)")
            }
        }

        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        container.viewContext.automaticallyMergesChangesFromParent = true
    }

    func saveContext() throws {
        guard viewContext.hasChanges else { return }
        try viewContext.save()
    }
}
```

- [ ] **Step 6: Run test to verify it passes**

Run:

```sh
xcodebuild test -project Trily.xcodeproj -scheme Trily -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData
```

Expected: PASS for `CoreDataStackTests`.

- [ ] **Step 7: Commit**

```sh
git add Trily/Data/TrilyDataModel.xcdatamodeld Trily/Data/CoreDataStack.swift TrilyTests/CoreDataStackTests.swift Trily.xcodeproj/project.pbxproj
git commit -m "feat: add core data stack"
```

## Task 2: Add Domain Models, User Repository, And Auth Service

**Files:**
- Create: `Trily/Domain/Models/UserRecord.swift`
- Create: `Trily/Data/Repositories/UserRepository.swift`
- Create: `Trily/Domain/Services/AuthService.swift`
- Create: `TrilyTests/AuthServiceTests.swift`
- Create: `TrilyTests/UserRepositoryTests.swift`

**Interfaces:**
- Consumes: `CoreDataStack.init(inMemory:)`, `CoreDataStack.viewContext`
- Produces: `struct UserRecord`
- Produces: `struct UserProfileStats`
- Produces: `enum UserRelationType: String`
- Produces: `final class UserRepository`
- Produces: `final class AuthService`
- Produces: `AuthService.login(account:password:) throws -> UserRecord`
- Produces: `AuthService.register(account:password:) throws -> UserRecord`
- Produces: `AuthService.continueAsGuest() throws -> UserRecord`

- [ ] **Step 1: Write failing auth and relation tests**

Create `TrilyTests/AuthServiceTests.swift`:

```swift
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
        XCTAssertTrue(guest.displayName.contains("Guest"))
    }
}
```

Create `TrilyTests/UserRepositoryTests.swift`:

```swift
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
```

- [ ] **Step 2: Run tests to verify they fail**

Run:

```sh
xcodebuild test -project Trily.xcodeproj -scheme Trily -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData
```

Expected: FAIL because `UserRecord`, `UserRepository`, and `AuthService` do not exist yet.

- [ ] **Step 3: Implement domain models**

Create `Trily/Domain/Models/UserRecord.swift`:

```swift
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
```

- [ ] **Step 4: Implement `UserRepository`**

Create `Trily/Data/Repositories/UserRepository.swift` with methods:

```swift
import CoreData
import Foundation

final class UserRepository {
    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext) {
        self.context = context
    }

    func createUser(account: String, passwordHash: String, displayName: String, isGuest: Bool) throws -> UserRecord {
        let now = Date()
        let object = NSEntityDescription.insertNewObject(forEntityName: "UserEntity", into: context)
        let id = UUID()
        object.setValue(id, forKey: "id")
        object.setValue(account, forKey: "account")
        object.setValue(passwordHash, forKey: "passwordHash")
        object.setValue(displayName, forKey: "displayName")
        object.setValue("person.crop.circle", forKey: "avatarName")
        object.setValue("", forKey: "bio")
        object.setValue(isGuest, forKey: "isGuest")
        object.setValue(now, forKey: "createdAt")
        object.setValue(now, forKey: "updatedAt")
        try context.save()
        return UserRecord(id: id, account: account, displayName: displayName, avatarName: "person.crop.circle", bio: "", isGuest: isGuest)
    }

    func user(account: String) throws -> NSManagedObject? {
        let request = NSFetchRequest<NSManagedObject>(entityName: "UserEntity")
        request.predicate = NSPredicate(format: "account == %@", account)
        request.fetchLimit = 1
        return try context.fetch(request).first
    }

    func record(from object: NSManagedObject) -> UserRecord {
        UserRecord(
            id: object.value(forKey: "id") as? UUID ?? UUID(),
            account: object.value(forKey: "account") as? String ?? "",
            displayName: object.value(forKey: "displayName") as? String ?? "",
            avatarName: object.value(forKey: "avatarName") as? String ?? "person.crop.circle",
            bio: object.value(forKey: "bio") as? String ?? "",
            isGuest: object.value(forKey: "isGuest") as? Bool ?? false
        )
    }

    func updateProfile(userID: UUID, displayName: String, bio: String, avatarName: String) throws -> UserRecord {
        let request = NSFetchRequest<NSManagedObject>(entityName: "UserEntity")
        request.predicate = NSPredicate(format: "id == %@", userID as CVarArg)
        request.fetchLimit = 1
        guard let object = try context.fetch(request).first else {
            throw RepositoryError.userNotFound
        }
        object.setValue(displayName, forKey: "displayName")
        object.setValue(bio, forKey: "bio")
        object.setValue(avatarName, forKey: "avatarName")
        object.setValue(Date(), forKey: "updatedAt")
        try context.save()
        return record(from: object)
    }

    func createRelation(from sourceUserID: UUID, to targetUserID: UUID, type: UserRelationType) throws {
        let object = NSEntityDescription.insertNewObject(forEntityName: "UserRelationEntity", into: context)
        object.setValue(UUID(), forKey: "id")
        object.setValue(sourceUserID, forKey: "sourceUserID")
        object.setValue(targetUserID, forKey: "targetUserID")
        object.setValue(type.rawValue, forKey: "type")
        object.setValue(Date(), forKey: "createdAt")
        try context.save()
    }

    func profileStats(for userID: UUID) throws -> UserProfileStats {
        let following = try countRelations(source: userID, target: nil, type: .follow)
        let followers = try countRelations(source: nil, target: userID, type: .follow)
        let blocked = try countRelations(source: userID, target: nil, type: .block)
        return UserProfileStats(followingCount: following, followerCount: followers, blockedCount: blocked)
    }

    private func countRelations(source: UUID?, target: UUID?, type: UserRelationType) throws -> Int {
        let request = NSFetchRequest<NSManagedObject>(entityName: "UserRelationEntity")
        var predicates = [NSPredicate(format: "type == %@", type.rawValue)]
        if let source {
            predicates.append(NSPredicate(format: "sourceUserID == %@", source as CVarArg))
        }
        if let target {
            predicates.append(NSPredicate(format: "targetUserID == %@", target as CVarArg))
        }
        request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: predicates)
        return try context.count(for: request)
    }

    enum RepositoryError: Error, Equatable {
        case userNotFound
    }
}
```

- [ ] **Step 5: Implement `AuthService`**

Create `Trily/Domain/Services/AuthService.swift`:

```swift
import CoreData
import Foundation

final class AuthService {
    private let userRepository: UserRepository

    init(userRepository: UserRepository) {
        self.userRepository = userRepository
    }

    func register(account: String, password: String) throws -> UserRecord {
        let normalizedAccount = account.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !normalizedAccount.isEmpty, !password.isEmpty else {
            throw AuthError.invalidInput
        }
        if try userRepository.user(account: normalizedAccount) != nil {
            throw AuthError.accountAlreadyExists
        }
        return try userRepository.createUser(
            account: normalizedAccount,
            passwordHash: hash(password),
            displayName: "New User",
            isGuest: false
        )
    }

    func login(account: String, password: String) throws -> UserRecord {
        let normalizedAccount = account.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard let object = try userRepository.user(account: normalizedAccount) else {
            throw AuthError.accountNotFound
        }
        guard object.value(forKey: "passwordHash") as? String == hash(password) else {
            throw AuthError.wrongPassword
        }
        return userRepository.record(from: object)
    }

    func continueAsGuest() throws -> UserRecord {
        let account = "guest-\(UUID().uuidString)"
        return try userRepository.createUser(
            account: account,
            passwordHash: "",
            displayName: "Guest",
            isGuest: true
        )
    }

    private func hash(_ password: String) -> String {
        String(password.reversed()) + "#trily"
    }

    enum AuthError: Error, Equatable {
        case invalidInput
        case accountAlreadyExists
        case accountNotFound
        case wrongPassword
    }
}
```

- [ ] **Step 6: Run tests to verify they pass**

Run:

```sh
xcodebuild test -project Trily.xcodeproj -scheme Trily -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData
```

Expected: PASS for `CoreDataStackTests`, `AuthServiceTests`, and `UserRepositoryTests`.

- [ ] **Step 7: Commit**

```sh
git add Trily/Domain Trily/Data/Repositories TrilyTests/AuthServiceTests.swift TrilyTests/UserRepositoryTests.swift
git commit -m "feat: add auth data layer"
```

## Task 3: Seed Posts And Messages For Main Tabs

**Files:**
- Create: `Trily/Domain/Models/PostRecord.swift`
- Create: `Trily/Domain/Models/MessageRecord.swift`
- Create: `Trily/Data/Repositories/PostRepository.swift`
- Create: `Trily/Data/Repositories/MessageRepository.swift`

**Interfaces:**
- Consumes: `CoreDataStack.viewContext`
- Produces: `PostRepository.seedPostsIfNeeded(authorID:) throws`
- Produces: `PostRepository.fetchPosts() throws -> [PostRecord]`
- Produces: `MessageRepository.seedMessagesIfNeeded(currentUserID:) throws`
- Produces: `MessageRepository.fetchThreads() throws -> [MessageThreadRecord]`

- [ ] **Step 1: Write failing repository smoke tests**

Add to `TrilyTests/UserRepositoryTests.swift`:

```swift
func testSeededPostsAndThreadsCanBeFetched() throws {
    let stack = CoreDataStack(inMemory: true)
    let userRepository = UserRepository(context: stack.viewContext)
    let user = try userRepository.createUser(account: "main", passwordHash: "1", displayName: "Main", isGuest: false)
    let postRepository = PostRepository(context: stack.viewContext)
    let messageRepository = MessageRepository(context: stack.viewContext)

    try postRepository.seedPostsIfNeeded(authorID: user.id)
    try messageRepository.seedMessagesIfNeeded(currentUserID: user.id)

    XCTAssertFalse(try postRepository.fetchPosts().isEmpty)
    XCTAssertFalse(try messageRepository.fetchThreads().isEmpty)
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run:

```sh
xcodebuild test -project Trily.xcodeproj -scheme Trily -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData
```

Expected: FAIL because `PostRepository`, `MessageRepository`, `PostRecord`, and `MessageThreadRecord` do not exist yet.

- [ ] **Step 3: Implement records and repositories**

Create `Trily/Domain/Models/PostRecord.swift`:

```swift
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
```

Create `Trily/Domain/Models/MessageRecord.swift`:

```swift
import Foundation

struct MessageThreadRecord: Equatable {
    let id: UUID
    let participantAID: UUID
    let participantBID: UUID
    let lastMessageText: String
    let unreadCount: Int64
    let updatedAt: Date
}
```

Create `Trily/Data/Repositories/PostRepository.swift` and `Trily/Data/Repositories/MessageRepository.swift` with KVC-based Core Data inserts and fetches. `fetchPosts()` sorts by `createdAt` descending. `fetchThreads()` sorts by `updatedAt` descending.

- [ ] **Step 4: Run tests to verify they pass**

Run:

```sh
xcodebuild test -project Trily.xcodeproj -scheme Trily -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData
```

Expected: PASS for all repository tests.

- [ ] **Step 5: Commit**

```sh
git add Trily/Domain/Models/PostRecord.swift Trily/Domain/Models/MessageRecord.swift Trily/Data/Repositories/PostRepository.swift Trily/Data/Repositories/MessageRepository.swift TrilyTests/UserRepositoryTests.swift
git commit -m "feat: add feed and message repositories"
```

## Task 4: Replace Storyboard Entry With App Coordinator

**Files:**
- Create: `Trily/App/AppCoordinator.swift`
- Create: `Trily/App/AppSession.swift`
- Modify: `Trily/SceneDelegate.swift`
- Modify: `Trily/Info.plist`
- Modify: `Trily.xcodeproj/project.pbxproj`

**Interfaces:**
- Consumes: `CoreDataStack`, `UserRepository`, `PostRepository`, `MessageRepository`, `AuthService`
- Produces: `final class AppCoordinator`
- Produces: `AppCoordinator.start()`
- Produces: `AppCoordinator.showAuth()`
- Produces: `AppCoordinator.showMain(user:)`

- [ ] **Step 1: Write failing coordinator construction test**

Create `TrilyTests/AppCoordinatorTests.swift`:

```swift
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
```

- [ ] **Step 2: Run tests to verify they fail**

Run:

```sh
xcodebuild test -project Trily.xcodeproj -scheme Trily -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData
```

Expected: FAIL because `AppCoordinator` does not exist.

- [ ] **Step 3: Implement session and coordinator**

Create `Trily/App/AppSession.swift`:

```swift
import Foundation

final class AppSession {
    var currentUser: UserRecord?
}
```

Create `Trily/App/AppCoordinator.swift`:

```swift
import UIKit

@MainActor
final class AppCoordinator {
    private let window: UIWindow
    private let coreDataStack: CoreDataStack
    private let session = AppSession()
    private lazy var userRepository = UserRepository(context: coreDataStack.viewContext)
    private lazy var postRepository = PostRepository(context: coreDataStack.viewContext)
    private lazy var messageRepository = MessageRepository(context: coreDataStack.viewContext)
    private lazy var authService = AuthService(userRepository: userRepository)

    init(window: UIWindow, coreDataStack: CoreDataStack = CoreDataStack()) {
        self.window = window
        self.coreDataStack = coreDataStack
    }

    func start() {
        showAuth()
        window.makeKeyAndVisible()
    }

    func showAuth() {
        let flow = AuthFlowController(authService: authService, userRepository: userRepository)
        flow.onAuthenticated = { [weak self] user in
            self?.showMain(user: user)
        }
        window.rootViewController = flow
    }

    func showMain(user: UserRecord) {
        session.currentUser = user
        try? postRepository.seedPostsIfNeeded(authorID: user.id)
        try? messageRepository.seedMessagesIfNeeded(currentUserID: user.id)
        window.rootViewController = MainContainerViewController(
            session: session,
            userRepository: userRepository,
            postRepository: postRepository,
            messageRepository: messageRepository
        )
    }
}
```

- [ ] **Step 4: Update app entry**

Modify `Trily/SceneDelegate.swift` so `scene(_:willConnectTo:options:)` creates `UIWindow(windowScene:)`, stores an `AppCoordinator`, and calls `start()`. Remove reliance on automatic storyboard window creation.

Modify `Trily/Info.plist` by removing the `UISceneStoryboardFile` key and `Main` value from the scene configuration.

Modify `Trily.xcodeproj/project.pbxproj` by removing `INFOPLIST_KEY_UIMainStoryboardFile = Main;` from Debug and Release app target build settings.

- [ ] **Step 5: Run tests and build**

Run:

```sh
xcodebuild test -project Trily.xcodeproj -scheme Trily -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData
xcodebuild -project Trily.xcodeproj -scheme Trily -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData build
```

Expected: tests PASS and build exits 0.

- [ ] **Step 6: Commit**

```sh
git add Trily/App Trily/SceneDelegate.swift Trily/Info.plist Trily.xcodeproj/project.pbxproj TrilyTests/AppCoordinatorTests.swift
git commit -m "feat: add app coordinator entry"
```

## Task 5: Build Custom Auth Navigation And Auth Screens

**Files:**
- Create: `Trily/UI/Shared/AppNavigationBar.swift`
- Create: `Trily/UI/Shared/FormControls.swift`
- Create: `Trily/UI/Auth/AuthFlowController.swift`
- Create: `Trily/UI/Auth/LoginViewController.swift`
- Create: `Trily/UI/Auth/RegisterViewController.swift`
- Create: `Trily/UI/Auth/ForgotPasswordViewController.swift`
- Create: `Trily/UI/ProfileSetup/ProfileSetupViewController.swift`

**Interfaces:**
- Consumes: `AuthService`, `UserRepository`, `UserRecord`
- Produces: `AuthFlowController.onAuthenticated: ((UserRecord) -> Void)?`
- Produces: `AuthFlowController.push(_:)`
- Produces: `AuthFlowController.pop()`
- Produces: `AppNavigationBar.configure(title:showsBackButton:onBack:)`

- [ ] **Step 1: Write failing auth flow test**

Create `TrilyTests/AuthFlowControllerTests.swift`:

```swift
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
```

- [ ] **Step 2: Run tests to verify they fail**

Run:

```sh
xcodebuild test -project Trily.xcodeproj -scheme Trily -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData
```

Expected: FAIL because `AuthFlowController` does not exist.

- [ ] **Step 3: Implement shared views and auth flow**

Create `AppNavigationBar` as a custom `UIView` with a title label, optional left back button, and optional right button container. Create `FormControls` with helper functions for styled text fields, primary buttons, secondary buttons, and `UIViewController.showAlert(title:message:)`.

Create `AuthFlowController` as a `UIViewController` subclass that stores `[UIViewController]`, implements `setRoot(_:)`, `push(_:)`, `pop()`, and exposes `visibleViewController`.

- [ ] **Step 4: Implement auth screens**

Create `LoginViewController`, `RegisterViewController`, `ForgotPasswordViewController`, and `ProfileSetupViewController`. Use `UIScrollView`, `UIStackView`, `UITextField`, `UIButton`, and `AppNavigationBar`. Wire actions through closures so `AuthFlowController` owns navigation. Login screen calls `authService.login` and `authService.continueAsGuest`. Register screen calls `authService.register` then pushes profile setup. Profile setup calls `userRepository.updateProfile` then triggers `onAuthenticated`.

- [ ] **Step 5: Run tests and build**

Run:

```sh
xcodebuild test -project Trily.xcodeproj -scheme Trily -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData
xcodebuild -project Trily.xcodeproj -scheme Trily -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData build
```

Expected: tests PASS and build exits 0.

- [ ] **Step 6: Commit**

```sh
git add Trily/UI/Shared Trily/UI/Auth Trily/UI/ProfileSetup TrilyTests/AuthFlowControllerTests.swift
git commit -m "feat: add custom auth flow"
```

## Task 6: Build Custom Main Container, Tab Bar, And Four Tabs

**Files:**
- Create: `Trily/UI/Main/MainContainerViewController.swift`
- Create: `Trily/UI/Main/MainTabBarView.swift`
- Create: `Trily/UI/Main/HomeViewController.swift`
- Create: `Trily/UI/Main/FeedViewController.swift`
- Create: `Trily/UI/Main/MessageListViewController.swift`
- Create: `Trily/UI/Main/ProfileViewController.swift`

**Interfaces:**
- Consumes: `AppSession`, repositories, records, `AppNavigationBar`
- Produces: `enum MainTab: CaseIterable`
- Produces: `MainTabBarView.onSelect: ((MainTab) -> Void)?`
- Produces: `MainContainerViewController.select(tab:)`

- [ ] **Step 1: Write failing tab selection test**

Create `TrilyTests/MainContainerTests.swift`:

```swift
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
```

- [ ] **Step 2: Run tests to verify they fail**

Run:

```sh
xcodebuild test -project Trily.xcodeproj -scheme Trily -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData
```

Expected: FAIL because `MainContainerViewController` and `MainTab` do not exist.

- [ ] **Step 3: Implement custom tab infrastructure**

Create `MainTab` with cases `home`, `feed`, `messages`, `profile`; each case provides title, symbol name, and selected symbol name. Create `MainTabBarView` with four custom buttons and a badge label for messages. Use a delegate closure to notify tab selection. Implement selected state without using `UITabBar` or `UITabBarItem`.

- [ ] **Step 4: Implement main container**

Create `MainContainerViewController` with `contentView`, `tabBarView`, `selectedTab`, and a dictionary of child view controllers. `select(tab:)` removes the previous child using `willMove(toParent:)`, `removeFromParent()`, and adds the new child using `addChild(_:)`, `didMove(toParent:)`.

- [ ] **Step 5: Implement four tabs**

Create:

```swift
final class HomeViewController: UIViewController
final class FeedViewController: UIViewController
final class MessageListViewController: UIViewController
final class ProfileViewController: UIViewController
```

Each tab uses `AppNavigationBar` at the top and a scrollable content area. Home shows greeting and account type. Feed shows `PostRecord` cards. Message list shows `MessageThreadRecord` rows. Profile shows current user profile and `UserProfileStats`.

- [ ] **Step 6: Run tests and build**

Run:

```sh
xcodebuild test -project Trily.xcodeproj -scheme Trily -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData
xcodebuild -project Trily.xcodeproj -scheme Trily -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData build
```

Expected: tests PASS and build exits 0.

- [ ] **Step 7: Commit**

```sh
git add Trily/UI/Main TrilyTests/MainContainerTests.swift
git commit -m "feat: add custom main tabs"
```

## Task 7: Final Verification And Cleanup

**Files:**
- Modify only files required to fix compile errors, warnings, or missed spec requirements.

**Interfaces:**
- Consumes: all previous tasks.
- Produces: a buildable app with custom auth flow, custom main tab interface, and Core Data entities.

- [ ] **Step 1: Verify no business storyboard entry remains**

Run:

```sh
rg -n "UIMainStoryboardFile|UISceneStoryboardFile|UITabBarController|UINavigationController" Trily Trily.xcodeproj/project.pbxproj
```

Expected: no `UIMainStoryboardFile` or `UISceneStoryboardFile` references for business entry. No subclasses or instantiations of `UITabBarController` or `UINavigationController` in app source.

- [ ] **Step 2: Verify tests**

Run:

```sh
xcodebuild test -project Trily.xcodeproj -scheme Trily -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData
```

Expected: all XCTest cases pass. If this machine still reports `xcode-select` pointing to CommandLineTools, record the exact failure in the final response.

- [ ] **Step 3: Verify build**

Run:

```sh
xcodebuild -project Trily.xcodeproj -scheme Trily -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData build
```

Expected: build exits 0. If this machine still reports `xcode-select` pointing to CommandLineTools, record the exact failure in the final response.

- [ ] **Step 4: Inspect changed files**

Run:

```sh
git status --short
git diff --stat
```

Expected: changed files are limited to app source, Core Data model, test target, project configuration, and plan/spec docs. `AGENTS.md` remains untouched unless the user asks to track it.

- [ ] **Step 5: Commit final fixes**

```sh
git add Trily TrilyTests Trily.xcodeproj/project.pbxproj docs/superpowers/plans/2026-07-09-auth-main-coredata.md
git commit -m "feat: add auth flow core data and custom tabs"
```

## Self-Review

- Spec coverage: this plan covers pure-code UIKit UI, custom auth navigation, custom main tab container, Core Data entities for users, relations, posts, message threads, and messages, guest login without permissions, storyboard entry removal, and build verification.
- Scope check: the work is large but coherent as one initial app foundation because all tasks converge on a single runnable vertical slice.
- Type consistency: `UserRecord`, `UserProfileStats`, `PostRecord`, `MessageThreadRecord`, `CoreDataStack`, `UserRepository`, `AuthService`, `AppCoordinator`, `AuthFlowController`, `MainTabBarView`, and `MainContainerViewController` are referenced with consistent names across tasks.
