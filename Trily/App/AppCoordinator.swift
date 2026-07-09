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
        let controller = UIViewController()
        controller.view.backgroundColor = .systemBackground
        window.rootViewController = controller
        _ = authService
    }

    func showMain(user: UserRecord) {
        session.currentUser = user
        try? postRepository.seedPostsIfNeeded(authorID: user.id)
        try? messageRepository.seedMessagesIfNeeded(currentUserID: user.id)

        let controller = UIViewController()
        controller.view.backgroundColor = .systemBackground
        window.rootViewController = controller
    }
}
