import SnapKit
import UIKit

@MainActor
final class MainContainerViewController: UIViewController {
    private let session: AppSession
    private let memberRepository: MemberRepository
    private let entryRepository: EntryRepository
    private let replyRepository: ReplyRepository
    private let noteRepository: NoteRepository
    private let travelActivityRepository: TravelActivityRepository
    private let onLogOut: () -> Void
    private let contentView = UIView()
    private let tabBarView = MainTabBarView()
    private var currentViewController: UIViewController?
    private var cachedViewControllers: [MainTab: UIViewController] = [:]
    private var isTabBarHidden = false

    private(set) var selectedTab: MainTab = .home

    init(
        session: AppSession,
        memberRepository: MemberRepository,
        entryRepository: EntryRepository,
        replyRepository: ReplyRepository,
        noteRepository: NoteRepository,
        travelActivityRepository: TravelActivityRepository,
        onLogOut: @escaping () -> Void
    ) {
        self.session = session
        self.memberRepository = memberRepository
        self.entryRepository = entryRepository
        self.replyRepository = replyRepository
        self.noteRepository = noteRepository
        self.travelActivityRepository = travelActivityRepository
        self.onLogOut = onLogOut
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
        select(tab: .home)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if !isTabBarHidden {
            view.bringSubviewToFront(tabBarView)
        }
    }

    func select(tab: MainTab) {
        loadViewIfNeeded()
        selectedTab = tab
        tabBarView.select(tab: tab)

        let nextViewController = viewController(for: tab)
        if let navigationController = nextViewController as? UINavigationController {
            updateTabBarVisibility(for: navigationController, animated: false)
        }

        guard currentViewController !== nextViewController else { return }

        if let currentViewController {
            currentViewController.willMove(toParent: nil)
            currentViewController.view.removeFromSuperview()
            currentViewController.removeFromParent()
        }

        addChild(nextViewController)
        contentView.addSubview(nextViewController.view)
        nextViewController.view.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        nextViewController.didMove(toParent: self)
        currentViewController = nextViewController
    }

    private func setupView() {
        view.backgroundColor = .systemBackground

        tabBarView.onSelect = { [weak self] tab in
            guard let self else { return }
            guard tab == .home || GuestAccessGuard.allow(
                session: session,
                presenting: self,
                onLogIn: onLogOut
            ) else {
                tabBarView.select(tab: selectedTab)
                return
            }
            select(tab: tab)
        }

        view.addSubview(contentView)
        view.addSubview(tabBarView)

        contentView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        tabBarView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.bottom.equalTo(view.safeAreaLayoutGuide)
        }
    }

    private func viewController(for tab: MainTab) -> UIViewController {
        if let cached = cachedViewControllers[tab] {
            return cached
        }

        let rootController: UIViewController
        switch tab {
        case .home:
            rootController = TrilyHomeViewController(
                session: session,
                memberRepository: memberRepository,
                entryRepository: entryRepository,
                replyRepository: replyRepository,
                travelActivityRepository: travelActivityRepository,
                onLogOut: onLogOut
            )
        case .feed:
            rootController = TrilyVideoFeedViewController(
                session: session,
                memberRepository: memberRepository,
                entryRepository: entryRepository,
                replyRepository: replyRepository,
                onLogOut: onLogOut
            )
        case .notes:
            rootController = TrilyInboxViewController(
                session: session,
                memberRepository: memberRepository,
                entryRepository: entryRepository,
                replyRepository: replyRepository,
                noteRepository: noteRepository,
                onLogOut: onLogOut
            )
        case .profile:
            rootController = TrilyProfileViewController(
                session: session,
                memberRepository: memberRepository,
                entryRepository: entryRepository,
                replyRepository: replyRepository,
                onLogOut: onLogOut
            )
        }

        let navigationController = SwipeBackNavigationController(rootViewController: rootController)
        navigationController.setNavigationBarHidden(true, animated: false)
        navigationController.delegate = self
        cachedViewControllers[tab] = navigationController
        return navigationController
    }

    private func updateTabBarVisibility(for navigationController: UINavigationController, animated: Bool) {
        let topViewController = navigationController.topViewController
        let shouldHide = topViewController.map {
            shouldHideTabBar(for: $0, in: navigationController)
        } ?? false
        setTabBarHidden(shouldHide, animated: animated)
    }

    private func shouldHideTabBar(
        for viewController: UIViewController,
        in navigationController: UINavigationController
    ) -> Bool {
        let isRootViewController = navigationController.viewControllers.first === viewController
        return !isRootViewController || viewController.hidesBottomBarWhenPushed
    }

    private func setTabBarHidden(_ isHidden: Bool, animated: Bool = true) {
        guard isHidden != isTabBarHidden else { return }
        isTabBarHidden = isHidden

        if !isHidden {
            tabBarView.isHidden = false
            view.bringSubviewToFront(tabBarView)
        }

        tabBarView.isUserInteractionEnabled = !isHidden
        let duration: TimeInterval = animated ? (isHidden ? 0.12 : 0.2) : 0
        let animations = {
            self.tabBarView.alpha = isHidden ? 0 : 1
            self.tabBarView.transform = isHidden
                ? CGAffineTransform(translationX: 0, y: 18).scaledBy(x: 0.98, y: 0.98)
                : .identity
        }

        guard duration > 0 else {
            animations()
            tabBarView.isHidden = isHidden
            return
        }

        UIView.animate(
            withDuration: duration,
            delay: 0,
            usingSpringWithDamping: isHidden ? 1 : 0.9,
            initialSpringVelocity: isHidden ? 0 : 0.2,
            options: [.beginFromCurrentState, .allowUserInteraction, .curveEaseInOut],
            animations: animations,
            completion: { _ in
                self.tabBarView.isHidden = isHidden
            }
        )
    }
}

extension MainContainerViewController: UINavigationControllerDelegate {
    func navigationController(
        _ navigationController: UINavigationController,
        willShow viewController: UIViewController,
        animated: Bool
    ) {
        let shouldHide = shouldHideTabBar(for: viewController, in: navigationController)
        setTabBarHidden(shouldHide, animated: animated && !shouldHide)
    }

    func navigationController(
        _ navigationController: UINavigationController,
        didShow viewController: UIViewController,
        animated: Bool
    ) {
        updateTabBarVisibility(for: navigationController, animated: false)
    }
}
