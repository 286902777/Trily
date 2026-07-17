import UIKit

@MainActor
final class AppCoordinator {
    private let window: UIWindow
    private let coreDataStack: CoreDataStack
    private let session = AppSession()
    private lazy var userRepository = UserRepository(context: coreDataStack.viewContext)
    private lazy var postRepository = PostRepository(context: coreDataStack.viewContext)
    private lazy var commentRepository = CommentRepository(context: coreDataStack.viewContext)
    private lazy var messageRepository = MessageRepository(context: coreDataStack.viewContext)
    private lazy var seedDataService = SeedDataService(
        userRepository: userRepository,
        postRepository: postRepository,
        commentRepository: commentRepository,
        messageRepository: messageRepository
    )
    private lazy var authService = AuthService(userRepository: userRepository)

    init(window: UIWindow, coreDataStack: CoreDataStack = CoreDataStack()) {
        self.window = window
        self.coreDataStack = coreDataStack
    }

    func start() {
        try? seedDataService.seedAppDataIfNeeded()
        if let userID = session.persistedUserID,
           let object = try? userRepository.user(id: userID) {
            showMain(user: userRepository.record(from: object))
        } else {
            session.clear()
            showAuth()
        }
        window.makeKeyAndVisible()
    }

    func showAuth() {
        let flow = AuthFlowController(authService: authService, userRepository: userRepository)
        flow.onAuthenticated = { [weak self] user in
            self?.showMain(user: user)
        }
        setRootViewController(flow)
    }

    func showMain(user: UserRecord) {
        session.currentUser = user
        try? seedDataService.seedCurrentUserDataIfNeeded(currentUser: user)
        setRootViewController(MainContainerViewController(
            session: session,
            userRepository: userRepository,
            postRepository: postRepository,
            commentRepository: commentRepository,
            messageRepository: messageRepository,
            onLogOut: { [weak self] in
                self?.session.clear()
                self?.showAuth()
            }
        ))
    }

    private func setRootViewController(_ viewController: UIViewController) {
        window.rootViewController = viewController
        UIView.transition(
            with: window,
            duration: 0.22,
            options: [.transitionCrossDissolve, .allowAnimatedContent],
            animations: nil
        )
    }
}
