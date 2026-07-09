import UIKit

@MainActor
final class MainContainerViewController: UIViewController {
    private let session: AppSession
    private let userRepository: UserRepository
    private let postRepository: PostRepository
    private let messageRepository: MessageRepository
    private let contentView = UIView()
    private let tabBarView = MainTabBarView()
    private var currentViewController: UIViewController?
    private var cachedViewControllers: [MainTab: UIViewController] = [:]

    private(set) var selectedTab: MainTab = .home

    init(
        session: AppSession,
        userRepository: UserRepository,
        postRepository: PostRepository,
        messageRepository: MessageRepository
    ) {
        self.session = session
        self.userRepository = userRepository
        self.postRepository = postRepository
        self.messageRepository = messageRepository
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
        updateUnreadBadge()
        select(tab: .home)
    }

    func select(tab: MainTab) {
        loadViewIfNeeded()
        selectedTab = tab
        tabBarView.select(tab: tab)

        let nextViewController = viewController(for: tab)
        guard currentViewController !== nextViewController else { return }

        if let currentViewController {
            currentViewController.willMove(toParent: nil)
            currentViewController.view.removeFromSuperview()
            currentViewController.removeFromParent()
        }

        addChild(nextViewController)
        contentView.addSubview(nextViewController.view)
        nextViewController.view.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            nextViewController.view.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            nextViewController.view.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            nextViewController.view.topAnchor.constraint(equalTo: contentView.topAnchor),
            nextViewController.view.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])
        nextViewController.didMove(toParent: self)
        currentViewController = nextViewController
    }

    private func setupView() {
        view.backgroundColor = .systemBackground

        contentView.translatesAutoresizingMaskIntoConstraints = false
        tabBarView.onSelect = { [weak self] tab in
            self?.select(tab: tab)
        }

        view.addSubview(contentView)
        view.addSubview(tabBarView)

        NSLayoutConstraint.activate([
            contentView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            contentView.topAnchor.constraint(equalTo: view.topAnchor),
            contentView.bottomAnchor.constraint(equalTo: tabBarView.topAnchor),

            tabBarView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tabBarView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tabBarView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
    }

    private func viewController(for tab: MainTab) -> UIViewController {
        if let cached = cachedViewControllers[tab] {
            return cached
        }

        let controller: UIViewController
        switch tab {
        case .home:
            controller = HomeViewController(session: session)
        case .feed:
            controller = FeedViewController(postRepository: postRepository)
        case .messages:
            controller = MessageListViewController(messageRepository: messageRepository)
        case .profile:
            controller = ProfileViewController(session: session, userRepository: userRepository)
        }
        cachedViewControllers[tab] = controller
        return controller
    }

    private func updateUnreadBadge() {
        let unread = (try? messageRepository.fetchThreads().reduce(Int64(0)) { $0 + $1.unreadCount }) ?? 0
        tabBarView.setUnreadCount(unread)
    }
}
