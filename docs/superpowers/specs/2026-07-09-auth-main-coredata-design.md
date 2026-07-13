# Trily Authentication, Main Interface, and Core Data Design

## Background

Trily started as a basic UIKit iOS app with the business entry still tied to `Main.storyboard`. The source was mainly `AppDelegate.swift`, `SceneDelegate.swift`, and an empty `ViewController.swift`. The goal is to build a complete local authentication flow, a custom main interface, and a Core Data-backed local data model.

## Goals

- Build all business UI with pure-code UIKit.
- Do not use `UITabBarController` as the business main container.
- Do not use `UINavigationController` as the business navigation container.
- Remove business-entry dependency on `Main.storyboard` and create the window and root controller in `SceneDelegate`.
- Provide complete login, guest login, registration, forgot-password, and profile setup flows.
- After login, show a custom main container with a custom bottom tab bar for Home, Feed, Messages, and Profile.
- Use Core Data for users, user relationships, posts, message threads, and messages.
- Do not restrict guest permissions in this pass; guests can enter the main interface and permissions can be refined later.

## Non-Goals

- Do not connect a real backend, SMS, email service, or third-party login.
- Do not implement advanced guest restrictions, posting permissions, blocking behavior, or blacklist enforcement.
- Do not add another dependency manager.
- Do not implement complex image upload, push notifications, realtime chat, or network sync.
- Do not use system `UITabBarController` or `UINavigationController` for the business flow.

## Architecture

`SceneDelegate` creates the `UIWindow` and `AppCoordinator`. `AppCoordinator` owns the core services and switches root screens based on login, registration, profile setup, and main-app events. Authentication and the main interface both use custom container controllers so business navigation does not depend on system navigation containers.

The data layer uses `CoreDataStack` around `NSPersistentContainer`. The Core Data model is named `TrilyDataModel.xcdatamodeld`. Upper layers access data through `UserRepository`, `PostRepository`, `MessageRepository`, and `AuthService`, keeping view controllers away from direct `NSManagedObjectContext` work.

The UI layer is split into authentication, profile setup, main interface, and shared components. Authentication provides login, registration, and forgot password. Profile setup edits the user's basic profile. The main module uses `MainContainerViewController` to manage four child pages and `MainTabBarView`. Shared UI provides `AppNavigationBar`, buttons, input fields, and layout helpers.

## Screens and Navigation

App launch shows `AuthFlowController`. It is a custom navigation container with a `UIViewController` stack and methods such as `setRoot(_:)`, `push(_:)`, and `pop()`. It uses child-controller transitions and does not inherit from or wrap `UINavigationController`.

The login page provides account input, password input, a login button, guest login, a registration entry, and a forgot-password entry. Account login performs local validation and Core Data user lookup. Guest login creates or reuses a guest user and enters the main interface. Registration collects account, password, and password confirmation, then continues to profile setup. Forgot password shows local guidance without connecting an external service. Profile setup edits display name and bio, then enters the main interface.

The main interface uses `MainContainerViewController`. It contains a content container and `MainTabBarView`, switching among `HomeViewController`, `FeedViewController`, `MessageListViewController`, and `ProfileViewController`. Each page uses `AppNavigationBar` for title and necessary actions.

## Custom Tab Bar

`MainTabBarView` presents Home, Feed, Messages, and Profile with SF Symbols and labels. It owns normal, selected, and disabled visual states and reserves a badge for unread messages. Taps notify `MainContainerViewController` through a delegate or closure.

The custom tab bar uses Auto Layout with a fixed height and bottom safe-area handling. It only owns display and interaction, not business pages. Selection state is driven by `MainContainerViewController`.

## Custom Navigation

`AppNavigationBar` is a regular `UIView` responsible for title, left back button, and right action button. In the auth flow, the back button calls `AuthFlowController.pop()`. Main pages show a title by default. Later secondary navigation can reuse the same navigation bar and lightweight routing.

`AuthFlowController` owns the authentication page stack. The current main interface only supports top-level tab switching. If deep navigation inside a tab is needed later, add a `ContentStackController` while keeping the custom-container approach.

## Core Data Model

`UserEntity` represents a user.

- `id: UUID`
- `account: String`
- `passwordHash: String`
- `displayName: String`
- `avatarName: String`
- `bio: String`
- `isGuest: Bool`
- `createdAt: Date`
- `updatedAt: Date`

`UserRelationEntity` represents follow and block relationships.

- `id: UUID`
- `sourceUserID: UUID`
- `targetUserID: UUID`
- `type: String`, either `follow` or `block`
- `createdAt: Date`

Followers are derived by querying the reverse side of `type == follow`. Blocked users are queried through `type == block`.

`PostEntity` represents a feed post.

- `id: UUID`
- `authorID: UUID`
- `content: String`
- `imageName: String`
- `likeCount: Int64`
- `commentCount: Int64`
- `createdAt: Date`
- `updatedAt: Date`

`MessageThreadEntity` represents a conversation.

- `id: UUID`
- `participantAID: UUID`
- `participantBID: UUID`
- `lastMessageText: String`
- `unreadCount: Int64`
- `updatedAt: Date`

`MessageEntity` represents one message.

- `id: UUID`
- `threadID: UUID`
- `senderID: UUID`
- `receiverID: UUID`
- `text: String`
- `isRead: Bool`
- `createdAt: Date`

The first version links entities through UUID fields to reduce model-generation and migration complexity. Core Data relationships can be added later when the business needs them.

## Data Flow

On launch, `AppCoordinator` creates `CoreDataStack`, repositories, and services. Login calls `AuthService.login(account:password:)` or `AuthService.continueAsGuest()`. Registration calls `AuthService.register(account:password:)`, then passes the user to profile setup. Profile setup calls `UserRepository.updateProfile(userID:displayName:bio:avatarName:)`, then `AppCoordinator.showMain(user:)`.

Each main tab reads data through its repository. Home shows a welcome summary and basic stats. Feed reads `PostEntity` records. Messages reads `MessageThreadEntity` records. Profile reads current user details plus following, follower, and blocked counts.

## Error Handling

Pages perform basic input validation for empty account, empty password, password mismatch, and empty display name. Services return explicit business errors such as account not found, wrong password, and duplicate account. Core Data save failures return a generic user-facing error and print details to the debug log.

All UI updates run on the main thread. The first version uses the main Core Data context for lightweight reads and writes to avoid unnecessary concurrency complexity. A background context can be added later as data volume grows.

## Testing and Verification

There is currently no test target. Keep data and authentication logic independent so XCTest can be added later. After implementation, run:

```sh
xcodebuild -project Trily.xcodeproj -scheme Trily -destination 'generic/platform=iOS Simulator' -derivedDataPath ./DerivedData build
```

If local `xcodebuild` still fails because `xcode-select` points to CommandLineTools, record the command, error, and environment assumption in the final notes.

## Implementation Boundaries

Keep the implementation small and focused. Modify `SceneDelegate.swift`, `Info.plist`, and project configuration only where needed to remove the business storyboard entry and include the Core Data model. Add new Swift files under `Trily/` by module. Keep `LaunchScreen.storyboard` as the system launch screen and do not place business UI there.

Do not submit `xcuserdata/`, `*.xcuserstate`, or DerivedData. Do not modify the bundle identifier, signing settings, deployment target, or supported-device range.
