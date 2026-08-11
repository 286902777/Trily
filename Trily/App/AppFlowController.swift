import UIKit

@MainActor
final class AppFlowController {
    private let window: UIWindow
    private let coreDataStack: CoreDataStack
    private let session = AppSession()
    private lazy var memberRepository = MemberRepository(context: coreDataStack.viewContext)
    private lazy var entryRepository = EntryRepository(context: coreDataStack.viewContext)
    private lazy var replyRepository = ReplyRepository(context: coreDataStack.viewContext)
    private lazy var noteRepository = NoteRepository(context: coreDataStack.viewContext)
    private lazy var travelActivityRepository = TravelActivityRepository(context: coreDataStack.viewContext)
    private lazy var seedDataService = SeedDataService(
        memberRepository: memberRepository,
        entryRepository: entryRepository,
        replyRepository: replyRepository,
        noteRepository: noteRepository,
        travelActivityRepository: travelActivityRepository
    )
    private lazy var authService = AuthService(memberRepository: memberRepository)

    init(window: UIWindow, coreDataStack: CoreDataStack = CoreDataStack()) {
        self.window = window
        self.coreDataStack = coreDataStack
    }

    func start() {
        try? seedDataService.seedAppDataIfNeeded()
        routeAfterAgreement()
        window.makeKeyAndVisible()
    }

    private func routeAfterAgreement() {
        guard EULAAgreementStore.isAccepted else {
            showRequiredEULA()
            return
        }

        if let memberID = session.persistedMemberID,
           let object = try? memberRepository.member(id: memberID) {
            showMain(member: memberRepository.record(from: object))
        } else {
            session.clear()
            showAuth()
        }
    }

    private func showRequiredEULA() {
        let controller = EULAViewController()
        controller.requiresAcceptance = true
        controller.onBack = { [weak self] in
            self?.showAuth()
        }
        controller.onAgree = { [weak self] in
            self?.routeAfterAgreement()
        }
        setRootViewController(controller)
    }

    func showAuth() {
        let flow = AuthFlowController(authService: authService, memberRepository: memberRepository)
        flow.onAuthenticated = { [weak self] member in
            self?.showMain(member: member)
        }
        setRootViewController(flow)
    }

    func showMain(member: MemberRecord) {
        guard EULAAgreementStore.isAccepted else {
            showRequiredEULA()
            return
        }

        session.currentMember = member
        try? seedDataService.seedCurrentMemberDataIfNeeded(currentMember: member)
        setRootViewController(MainContainerViewController(
            session: session,
            memberRepository: memberRepository,
            entryRepository: entryRepository,
            replyRepository: replyRepository,
            noteRepository: noteRepository,
            travelActivityRepository: travelActivityRepository,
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
