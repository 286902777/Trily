import SnapKit
import UIKit

@MainActor
final class TrilyHomeViewController: UIViewController {
    private let session: AppSession
    private let memberRepository: MemberRepository
    private let entryRepository: EntryRepository
    private let replyRepository: ReplyRepository
    private let travelActivityRepository: TravelActivityRepository
    private let onLogOut: () -> Void
    private let backgroundImageView = UIImageView(image: UIImage(named: "trily_page_background"))
    private let avatarImageView = UIImageView(image: UIImage(named: "home_avatar"))
    private let nameLabel = UILabel()
    private let welcomeLabel = UILabel()
    private let aiCardView = UIView()
    private let aiBackgroundImageView = UIImageView(image: UIImage(named: "conversation_bg"))
    private let aiPersonImageView = UIImageView(image: UIImage(named: "pople_bg"))
    private let aiTitleLabel = UILabel()
    private let aiBodyLabel = UILabel()
    private let beginButton = UIButton(type: .custom)
    private let buddiesTitleLabel = UILabel()
    private let buddiesAddButton = UIButton(type: .custom)
    private lazy var buddiesCollectionView = UICollectionView(frame: .zero, collectionViewLayout: makeBuddiesLayout())
    private let sectionTitleLabel = UILabel()
    private let addButton = UIButton(type: .custom)
    private lazy var collectionView = UICollectionView(frame: .zero, collectionViewLayout: makeSuggestionsLayout())
    private let emptyView = TEmptyView()
    private var buddiesDataSource: UICollectionViewDiffableDataSource<Int, HomeBuddy>?
    private var dataSource: UICollectionViewDiffableDataSource<Int, HomeSuggestion>?
    private var entryCreatedObserver: NSObjectProtocol?
    private var restrictionListObserver: NSObjectProtocol?
    private var profileChangedObserver: NSObjectProtocol?

    private var buddies: [HomeBuddy] = []
    private var travelActivities: [TravelActivityRecord] = []
    private var suggestions: [HomeSuggestion] = []

    init(
        session: AppSession,
        memberRepository: MemberRepository,
        entryRepository: EntryRepository,
        replyRepository: ReplyRepository,
        travelActivityRepository: TravelActivityRepository,
        onLogOut: @escaping () -> Void
    ) {
        self.session = session
        self.memberRepository = memberRepository
        self.entryRepository = entryRepository
        self.replyRepository = replyRepository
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
        setupEntryCreatedObserver()
        setupRestrictionListObserver()
        setupProfileChangedObserver()
        refreshSuggestions(animatingDifferences: false)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        nameLabel.text = displayName()
        avatarImageView.image = currentMemberAvatarImage()
        refreshSuggestions(animatingDifferences: false)
    }

    deinit {
        if let entryCreatedObserver {
            NotificationCenter.default.removeObserver(entryCreatedObserver)
        }
        if let restrictionListObserver {
            NotificationCenter.default.removeObserver(restrictionListObserver)
        }
        if let profileChangedObserver {
            NotificationCenter.default.removeObserver(profileChangedObserver)
        }
    }

    private func setupView() {
        view.backgroundColor = .black
        setupBackground()
        setupProfileHeader()
        setupAICard()
        setupBuddiesHeader()
        setupBuddiesCollectionView()
        setupSuggestionHeader()
        setupCollectionView()
        setupEmptyView()
    }

    private func setupBackground() {
        backgroundImageView.contentMode = .scaleAspectFill
        backgroundImageView.clipsToBounds = true

        view.addSubview(backgroundImageView)
        backgroundImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    private func setupProfileHeader() {
        avatarImageView.image = currentMemberAvatarImage()
        avatarImageView.contentMode = .scaleAspectFill
        avatarImageView.clipsToBounds = true
        avatarImageView.layer.cornerRadius = 29

        nameLabel.text = displayName()
        nameLabel.font = .monospacedSystemFont(ofSize: 18, weight: .bold)
        nameLabel.textColor = .black
        nameLabel.numberOfLines = 1

        welcomeLabel.text = "Welcome! Let's explore the world\ntogether."
        welcomeLabel.font = .monospacedSystemFont(ofSize: 12, weight: .regular)
        welcomeLabel.textColor = .black
        welcomeLabel.numberOfLines = 2

        let textStack = UIStackView(arrangedSubviews: [nameLabel, welcomeLabel])
        textStack.axis = .vertical
        textStack.spacing = 6
        textStack.alignment = .leading

        view.addSubview(avatarImageView)
        view.addSubview(textStack)

        avatarImageView.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.top.equalTo(view.safeAreaLayoutGuide).offset(9)
            make.width.height.equalTo(58)
        }

        textStack.snp.makeConstraints { make in
            make.leading.equalTo(avatarImageView.snp.trailing).offset(22)
            make.centerY.equalTo(avatarImageView)
            make.trailing.lessThanOrEqualTo(view.safeAreaLayoutGuide).offset(-20)
        }
    }

    private func setupAICard() {
        aiCardView.clipsToBounds = true
        aiCardView.layer.cornerRadius = 18

        aiBackgroundImageView.contentMode = .scaleAspectFill
        aiBackgroundImageView.clipsToBounds = true
        aiBackgroundImageView.isUserInteractionEnabled = true
        aiBackgroundImageView.addGestureRecognizer(
            UITapGestureRecognizer(target: self, action: #selector(openInterestAI))
        )

        aiPersonImageView.contentMode = .scaleAspectFit
        aiPersonImageView.clipsToBounds = false

        aiTitleLabel.text = "Trily AI"
        aiTitleLabel.font = .monospacedSystemFont(ofSize: 20, weight: .bold)
        aiTitleLabel.textColor = .black

        aiBodyLabel.text = "Hello! I'm here to assist with your\ntravel plans and make your journey\nperfect."
        aiBodyLabel.font = .monospacedSystemFont(ofSize: 10, weight: .regular)
        aiBodyLabel.textColor = .black
        aiBodyLabel.numberOfLines = 3

        beginButton.setTitle("Get Started", for: .normal)
        beginButton.setTitleColor(.white, for: .normal)
        beginButton.titleLabel?.font = .monospacedSystemFont(ofSize: 10, weight: .bold)
        beginButton.backgroundColor = .black
        beginButton.layer.cornerRadius = 14
        beginButton.contentEdgeInsets = UIEdgeInsets(top: 0, left: 12, bottom: 0, right: 12)
        beginButton.addTarget(self, action: #selector(openInterestAI), for: .touchUpInside)

        view.addSubview(aiCardView)
        aiCardView.addSubview(aiBackgroundImageView)
        aiCardView.addSubview(aiPersonImageView)
        aiCardView.addSubview(aiTitleLabel)
        aiCardView.addSubview(aiBodyLabel)
        aiCardView.addSubview(beginButton)

        aiCardView.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-20)
            make.top.equalTo(avatarImageView.snp.bottom).offset(30)
            make.height.equalTo(121)
        }

        aiBackgroundImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        aiPersonImageView.snp.makeConstraints { make in
            make.top.trailing.equalToSuperview()
            make.bottom.equalToSuperview().offset(16)
            make.width.equalTo(aiCardView.snp.width).multipliedBy(0.34)
        }

        aiTitleLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(13)
            make.top.equalToSuperview().offset(14)
        }

        aiBodyLabel.snp.makeConstraints { make in
            make.leading.equalTo(aiTitleLabel)
            make.top.equalTo(aiTitleLabel.snp.bottom).offset(8)
            make.trailing.lessThanOrEqualTo(aiPersonImageView.snp.leading).offset(-4)
        }

        beginButton.snp.makeConstraints { make in
            make.leading.equalTo(aiTitleLabel)
            make.top.equalTo(aiBodyLabel.snp.bottom).offset(6)
            make.height.equalTo(28)
        }
    }

    private func setupBuddiesHeader() {
        buddiesTitleLabel.text = "Find Buddies"
        buddiesTitleLabel.font = .monospacedSystemFont(ofSize: 20, weight: .bold)
        buddiesTitleLabel.textColor = .black

        configureAddButton(buddiesAddButton, action: #selector(openReleaseActivity))

        view.addSubview(buddiesTitleLabel)
        view.addSubview(buddiesAddButton)

        buddiesTitleLabel.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.top.equalTo(aiCardView.snp.bottom).offset(18)
            make.trailing.lessThanOrEqualTo(buddiesAddButton.snp.leading).offset(-12)
        }

        buddiesAddButton.snp.makeConstraints { make in
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-20)
            make.centerY.equalTo(buddiesTitleLabel)
            make.width.equalTo(67)
            make.height.equalTo(29)
        }
    }

    private func setupBuddiesCollectionView() {
        buddiesCollectionView.backgroundColor = .clear
        buddiesCollectionView.showsHorizontalScrollIndicator = false
        buddiesCollectionView.showsVerticalScrollIndicator = false
        buddiesCollectionView.alwaysBounceHorizontal = true
        buddiesCollectionView.alwaysBounceVertical = false
        buddiesCollectionView.isDirectionalLockEnabled = true
        buddiesCollectionView.contentInsetAdjustmentBehavior = .never
        buddiesCollectionView.delegate = self
        buddiesCollectionView.register(HomeBuddyCell.self, forCellWithReuseIdentifier: HomeBuddyCell.reuseIdentifier)

        buddiesDataSource = UICollectionViewDiffableDataSource<Int, HomeBuddy>(
            collectionView: buddiesCollectionView
        ) { [weak self] collectionView, indexPath, buddy in
            guard let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: HomeBuddyCell.reuseIdentifier,
                for: indexPath
            ) as? HomeBuddyCell else {
                return UICollectionViewCell()
            }
            cell.configure(
                with: buddy,
                onAvatar: { [weak self] in
                    self?.openBuddyProfile(buddy)
                },
                onMessage: { [weak self] in
                    self?.openActivityEditor(activityID: buddy.id)
                },
                onApply: { [weak self] in
                    self?.joinActivity(buddy)
                }
            )
            return cell
        }

        view.addSubview(buddiesCollectionView)
        buddiesCollectionView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.top.equalTo(buddiesTitleLabel.snp.bottom).offset(10)
            make.height.equalTo(169)
        }
    }

    private func setupSuggestionHeader() {
        sectionTitleLabel.text = "You Might Like"
        sectionTitleLabel.font = .monospacedSystemFont(ofSize: 20, weight: .bold)
        sectionTitleLabel.textColor = .black

        configureAddButton(addButton, action: #selector(openReleaseImage))

        view.addSubview(sectionTitleLabel)
        view.addSubview(addButton)

        sectionTitleLabel.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.top.equalTo(buddiesCollectionView.snp.bottom).offset(18)
            make.trailing.lessThanOrEqualTo(addButton.snp.leading).offset(-12)
        }

        addButton.snp.makeConstraints { make in
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-20)
            make.centerY.equalTo(sectionTitleLabel)
            make.width.equalTo(67)
            make.height.equalTo(29)
        }
    }

    private func configureAddButton(_ button: UIButton, action: Selector) {
        button.setImage(UIImage(named: "home_add")?.withRenderingMode(.alwaysOriginal), for: .normal)
        button.imageView?.contentMode = .scaleAspectFit
        button.addTarget(self, action: action, for: .touchUpInside)
    }

    private func setupCollectionView() {
        collectionView.backgroundColor = .clear
        collectionView.showsVerticalScrollIndicator = false
        collectionView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 108, right: 0)
        collectionView.verticalScrollIndicatorInsets = UIEdgeInsets(top: 0, left: 0, bottom: 108, right: 0)
        collectionView.contentInsetAdjustmentBehavior = .never
        collectionView.delegate = self
        collectionView.register(HomeSuggestionCell.self, forCellWithReuseIdentifier: HomeSuggestionCell.reuseIdentifier)

        dataSource = UICollectionViewDiffableDataSource<Int, HomeSuggestion>(
            collectionView: collectionView
        ) { [weak self] collectionView, indexPath, suggestion in
            guard let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: HomeSuggestionCell.reuseIdentifier,
                for: indexPath
            ) as? HomeSuggestionCell else {
                return UICollectionViewCell()
            }
            let isCurrentMember = suggestion.authorID == self?.session.currentMember?.id
            cell.configure(
                with: suggestion,
                showsMoreButton: !isCurrentMember,
                onMore: { [weak self] in self?.presentReportActions(for: suggestion.authorID) }
            )
            return cell
        }

        view.addSubview(collectionView)
        collectionView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.top.equalTo(sectionTitleLabel.snp.bottom).offset(20)
            make.bottom.equalToSuperview()
        }
    }

    private func setupEmptyView() {
        view.addSubview(emptyView)
        emptyView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.top.bottom.equalTo(collectionView)
        }
    }

    private func applySuggestions(animatingDifferences: Bool) {
        var buddiesSnapshot = NSDiffableDataSourceSnapshot<Int, HomeBuddy>()
        buddiesSnapshot.appendSections([0])
        buddiesSnapshot.appendItems(buddies)
        buddiesDataSource?.apply(buddiesSnapshot, animatingDifferences: animatingDifferences)

        var snapshot = NSDiffableDataSourceSnapshot<Int, HomeSuggestion>()
        snapshot.appendSections([0])
        snapshot.appendItems(suggestions)
        dataSource?.apply(snapshot, animatingDifferences: animatingDifferences)
        updateEmptyState()
    }

    private func updateEmptyState() {
        let isEmpty = suggestions.isEmpty
        emptyView.isHidden = !isEmpty
        collectionView.isHidden = isEmpty
    }

    private func reloadSuggestions() {
        guard let currentMemberID = session.currentMember?.id else {
            buddies = []
            travelActivities = []
            suggestions = []
            return
        }

        let entries = (try? entryRepository.fetchHomeEntries(currentMemberID: currentMemberID)) ?? []
        let members = (try? memberRepository.allMembers()) ?? []
        let membersByID = Dictionary(uniqueKeysWithValues: members.map { ($0.id, $0) })
        suggestions = entries.map {
            HomeSuggestion(
                id: $0.id,
                authorID: $0.authorID,
                imageName: $0.imageName,
                theme: $0.theme,
                caption: $0.content
            )
        }

        let activities = (try? travelActivityRepository.fetchActivities(currentMemberID: currentMemberID)) ?? []
        travelActivities = activities
        let joinedActivityIDs = (try? travelActivityRepository.joinedActivityIDs(memberID: currentMemberID)) ?? []
        buddies = activities.compactMap { activity in
            guard let member = membersByID[activity.hostMemberID] else {
                return nil
            }
            return HomeBuddy(
                id: activity.id,
                memberID: member.id,
                imageName: activity.imageName,
                avatarName: member.avatarName,
                displayName: member.displayName,
                tripTitle: activity.title,
                dateRange: Self.activityDateRange(start: activity.startDate, end: activity.endDate),
                budgetRange: Self.activityBudgetRange(
                    minimum: activity.minimumBudget,
                    maximum: activity.maximumBudget
                ),
                participantCount: activity.participantCount,
                capacity: activity.capacity,
                isJoined: joinedActivityIDs.contains(activity.id),
                isOwned: activity.hostMemberID == currentMemberID
            )
        }
    }

    private func joinActivity(_ buddy: HomeBuddy) {
        guard GuestAccessGuard.allow(
            session: session,
            presenting: self,
            onLogIn: onLogOut
        ) else { return }

        guard !buddy.isJoined, let memberID = session.currentMember?.id else { return }

        showLoading(note: "Joining...")
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            guard let self else { return }
            defer { hideLoading() }

            do {
                try travelActivityRepository.join(activityID: buddy.id, memberID: memberID)
                refreshSuggestions(animatingDifferences: true)
            } catch TravelActivityRepository.RepositoryError.activityIsFull {
                showToast(title: "Find Buddies", note: "This activity is already full.")
            } catch {
                showToast(title: "Find Buddies", note: "Unable to join this activity right now.")
            }
        }
    }

    private static func activityDateRange(start: Date, end: Date) -> String {
        "\(activityDateFormatter.string(from: start)) - \(activityDateFormatter.string(from: end))"
    }

    private static func activityBudgetRange(minimum: Int64, maximum: Int64) -> String {
        "$\(minimum) - $\(maximum)"
    }

    private static let activityDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "MMM d"
        return formatter
    }()

    private func refreshAfterEntryCreated() {
        refreshSuggestions(animatingDifferences: true)
    }

    private func refreshSuggestions(animatingDifferences: Bool) {
        reloadSuggestions()
        applySuggestions(animatingDifferences: animatingDifferences)
    }

    private func setupEntryCreatedObserver() {
        entryCreatedObserver = NotificationCenter.default.addObserver(
            forName: .trilyEntryCreated,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            Task { @MainActor [weak self] in
                if let entry = notification.object as? EntryRecord, entry.type != .dynamic {
                    return
                }
                self?.refreshSuggestions(animatingDifferences: true)
            }
        }
    }

    private func setupRestrictionListObserver() {
        restrictionListObserver = NotificationCenter.default.addObserver(
            forName: .trilyRestrictionListChanged,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.refreshSuggestions(animatingDifferences: true)
            }
        }
    }

    private func setupProfileChangedObserver() {
        profileChangedObserver = NotificationCenter.default.addObserver(
            forName: .trilyCurrentMemberProfileChanged,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.nameLabel.text = self.displayName()
                self.avatarImageView.image = self.currentMemberAvatarImage()
                self.refreshSuggestions(animatingDifferences: false)
            }
        }
    }

    private func makeSuggestionsLayout() -> UICollectionViewLayout {
        UICollectionViewCompositionalLayout { _, environment in
            let horizontalInset: CGFloat = 20
            let columnSpacing: CGFloat = 20
            let availableWidth = environment.container.effectiveContentSize.width - horizontalInset * 2
            let itemWidth = floor((availableWidth - columnSpacing) / 2)
            let imageWidth = max(0, itemWidth - 16)
            let imageHeight = imageWidth * 180 / 140
            let estimatedItemHeight = 8 + imageHeight + 9 + 36 + 8

            let itemSize = NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1),
                heightDimension: .estimated(estimatedItemHeight)
            )
            let item = NSCollectionLayoutItem(layoutSize: itemSize)
            let groupSize = NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1),
                heightDimension: .estimated(estimatedItemHeight)
            )
            let group = NSCollectionLayoutGroup.horizontal(layoutSize: groupSize, subitem: item, count: 2)
            group.interItemSpacing = .fixed(columnSpacing)

            let section = NSCollectionLayoutSection(group: group)
            section.interGroupSpacing = 15
            section.contentInsets = NSDirectionalEdgeInsets(
                top: 0,
                leading: horizontalInset,
                bottom: 24,
                trailing: horizontalInset
            )
            return section
        }
    }

    private func makeBuddiesLayout() -> UICollectionViewLayout {
        let itemSize = NSCollectionLayoutSize(
            widthDimension: .absolute(183),
            heightDimension: .absolute(169)
        )
        let item = NSCollectionLayoutItem(layoutSize: itemSize)
        let group = NSCollectionLayoutGroup.horizontal(layoutSize: itemSize, subitems: [item])
        let section = NSCollectionLayoutSection(group: group)
        section.interGroupSpacing = 19
        section.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 20, bottom: 0, trailing: 20)

        let configuration = UICollectionViewCompositionalLayoutConfiguration()
        configuration.scrollDirection = .horizontal
        return UICollectionViewCompositionalLayout(section: section, configuration: configuration)
    }

    private func displayName() -> String {
        guard let name = session.currentMember?.displayName.trimmingCharacters(in: .whitespacesAndNewlines), !name.isEmpty else {
            return "Zach Estes"
        }
        return name
    }

    private func currentMemberAvatarImage() -> UIImage? {
        guard let avatarName = session.currentMember?.avatarName, !avatarName.isEmpty else {
            return UIImage(named: "home_avatar")
        }
        return UIImage(named: avatarName)
            ?? LocalImageStore.image(from: avatarName)
            ?? UIImage(named: "home_avatar")
    }

    private func openBuddyProfile(_ buddy: HomeBuddy) {
        let controller = TrilyPublicProfileViewController(
            name: buddy.displayName,
            avatarImageName: buddy.avatarName,
            memberID: buddy.memberID,
            session: session,
            memberRepository: memberRepository,
            entryRepository: entryRepository,
            replyRepository: replyRepository,
            onLogOut: onLogOut
        )
        controller.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(controller, animated: true)
    }

    private func presentReportActions(for authorID: UUID) {
        guard GuestAccessGuard.allow(
            session: session,
            presenting: self,
            onLogIn: onLogOut
        ) else { return }

        guard let currentMemberID = session.currentMember?.id, currentMemberID != authorID else { return }
        let controller = TrilyModerationActionsViewController(
            currentMemberID: currentMemberID,
            targetMemberID: authorID,
            memberRepository: memberRepository,
            onShielded: { [weak self] in
                self?.refreshSuggestions(animatingDifferences: true)
            }
        )
        controller.modalPresentationStyle = .overFullScreen
        controller.modalTransitionStyle = .crossDissolve
        present(controller, animated: true)
    }

    @objc private func openReleaseImage() {
        let controller = TrilyPostComposerViewController(
            session: session,
            entryRepository: entryRepository,
            onEntryCreated: { [weak self] in
                self?.refreshAfterEntryCreated()
            }
        )
        navigationController?.pushViewController(controller, animated: true)
    }

    @objc private func openReleaseActivity() {
        let controller = TrilyActivityEditorViewController(
            session: session,
            travelActivityRepository: travelActivityRepository,
            onLogIn: onLogOut,
            onPublished: { [weak self] in
                self?.refreshSuggestions(animatingDifferences: true)
            }
        )
        controller.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(controller, animated: true)
    }

    private func openActivityEditor(activityID: UUID) {
        guard let memberID = session.currentMember?.id,
              let activity = travelActivities.first(where: { $0.id == activityID }),
              activity.hostMemberID == memberID else {
            return
        }

        let controller = TrilyActivityEditorViewController(
            session: session,
            travelActivityRepository: travelActivityRepository,
            activity: activity,
            onLogIn: onLogOut,
            onPublished: { [weak self] in
                self?.refreshSuggestions(animatingDifferences: true)
            }
        )
        controller.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(controller, animated: true)
    }

    @objc private func openInterestAI() {
        guard session.currentMember?.isGuest != true else {
            presentLogInPrompt()
            return
        }

        let controller = TrilyAIAssistantViewController(session: session, onLogOut: onLogOut)
        controller.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(controller, animated: true)
    }

    private func presentLogInPrompt() {
        guard presentedViewController == nil else { return }
        let controller = TrilyAuthenticationPromptViewController()
        controller.onLogIn = { [weak self] in
            self?.onLogOut()
        }
        controller.modalPresentationStyle = .overFullScreen
        controller.modalTransitionStyle = .crossDissolve
        present(controller, animated: true)
    }

    private func openDynamicDetail(at indexPath: IndexPath, suggestion: HomeSuggestion) {
        let controller = TrilyJourneyDetailViewController(
            entryID: suggestion.id,
            session: session,
            memberRepository: memberRepository,
            entryRepository: entryRepository,
            replyRepository: replyRepository,
            onLogIn: onLogOut
        )
        controller.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(controller, animated: true)
    }

    private func authorName(for authorID: UUID) -> String {
        guard let object = try? memberRepository.member(id: authorID) else {
            return "Apien"
        }
        return memberRepository.record(from: object).displayName
    }
}

extension TrilyHomeViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, shouldSelectItemAt indexPath: IndexPath) -> Bool {
        collectionView !== buddiesCollectionView
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let suggestion = dataSource?.itemIdentifier(for: indexPath) else { return }
        collectionView.deselectItem(at: indexPath, animated: true)
        openDynamicDetail(at: indexPath, suggestion: suggestion)
    }
}

nonisolated private struct HomeBuddy: Hashable, Sendable {
    let id: UUID
    let memberID: UUID
    let imageName: String
    let avatarName: String
    let displayName: String
    let tripTitle: String
    let dateRange: String
    let budgetRange: String
    let participantCount: Int64
    let capacity: Int64
    let isJoined: Bool
    let isOwned: Bool
}

nonisolated private struct HomeSuggestion: Hashable, Sendable {
    let id: UUID
    let authorID: UUID
    let imageName: String
    let theme: String
    let caption: String
}

private final class HomeBuddyCell: UICollectionViewCell {
    static let reuseIdentifier = "HomeBuddyCell"

    private let coverImageView = UIImageView()
    private let imageShadeView = UIView()
    private let statusLabel = UILabel()
    private let tripTitleLabel = UILabel()
    private let tripInfoLabel = UILabel()
    private let avatarImageView = UIImageView()
    private let nameLabel = UILabel()
    private let messageButton = UIButton(type: .custom)
    private let applyButton = UIButton(type: .custom)
    private var onAvatar: (() -> Void)?
    private var onMessage: (() -> Void)?
    private var onApply: (() -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        coverImageView.image = nil
        avatarImageView.image = nil
        avatarImageView.isUserInteractionEnabled = false
        onAvatar = nil
        onMessage = nil
        onApply = nil
    }

    func configure(
        with buddy: HomeBuddy,
        onAvatar: @escaping () -> Void,
        onMessage: @escaping () -> Void,
        onApply: @escaping () -> Void
    ) {
        coverImageView.image = resolvedImage(named: buddy.imageName, fallback: "home_reaction_park")
        avatarImageView.image = resolvedImage(named: buddy.avatarName, fallback: "home_avatar")
        tripTitleLabel.text = buddy.tripTitle
        tripInfoLabel.text = "\(buddy.dateRange)   \(buddy.budgetRange)"
        statusLabel.text = "Open \(buddy.participantCount)/\(buddy.capacity)"
        nameLabel.text = buddy.displayName
        avatarImageView.isUserInteractionEnabled = !buddy.isOwned
        self.onAvatar = buddy.isOwned ? nil : onAvatar
        self.onMessage = buddy.isOwned ? onMessage : nil
        self.onApply = buddy.isOwned ? nil : onApply
        messageButton.isHidden = !buddy.isOwned
        messageButton.isEnabled = buddy.isOwned
        applyButton.isHidden = buddy.isOwned
        applyButton.setTitle(buddy.isJoined ? "Joined" : "Apply to Join", for: .normal)
        applyButton.isEnabled = !buddy.isJoined
        applyButton.alpha = buddy.isJoined ? 0.72 : 1
    }

    private func setupView() {
        contentView.backgroundColor = UIColor(
            red: 240.0 / 255.0,
            green: 246.0 / 255.0,
            blue: 247.0 / 255.0,
            alpha: 1
        )
        contentView.layer.cornerRadius = 18
        contentView.layer.masksToBounds = true

        coverImageView.contentMode = .scaleAspectFill
        coverImageView.clipsToBounds = true

        imageShadeView.backgroundColor = UIColor.black.withAlphaComponent(0.24)

        statusLabel.text = "Open 1/4"
        statusLabel.font = .monospacedSystemFont(ofSize: 9, weight: .bold)
        statusLabel.textColor = .white
        statusLabel.textAlignment = .center
        statusLabel.backgroundColor = UIColor(red: 0.48, green: 0.87, blue: 0.10, alpha: 1)
        statusLabel.layer.cornerRadius = 10
        statusLabel.layer.masksToBounds = true

        tripTitleLabel.font = .monospacedSystemFont(ofSize: 13, weight: .bold)
        tripTitleLabel.textColor = .white
        tripTitleLabel.numberOfLines = 1
        tripTitleLabel.adjustsFontSizeToFitWidth = true
        tripTitleLabel.minimumScaleFactor = 0.72

        tripInfoLabel.font = .monospacedSystemFont(ofSize: 7, weight: .regular)
        tripInfoLabel.textColor = .white
        tripInfoLabel.numberOfLines = 1
        tripInfoLabel.adjustsFontSizeToFitWidth = true
        tripInfoLabel.minimumScaleFactor = 0.7

        avatarImageView.contentMode = .scaleAspectFill
        avatarImageView.clipsToBounds = true
        avatarImageView.layer.cornerRadius = 10
        avatarImageView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(handleAvatar)))

        nameLabel.font = .monospacedSystemFont(ofSize: 14, weight: .bold)
        nameLabel.textColor = .black
        nameLabel.numberOfLines = 1

        configureActionButton(
            messageButton,
            title: "Message Host",
            backgroundColor: UIColor(red: 0.91, green: 0.96, blue: 0.39, alpha: 1)
        )
        configureActionButton(
            applyButton,
            title: "Apply to Join",
            backgroundColor: UIColor(red: 0.68, green: 0.56, blue: 1.0, alpha: 1)
        )
        messageButton.addTarget(self, action: #selector(handleMessage), for: .touchUpInside)
        applyButton.addTarget(self, action: #selector(handleApply), for: .touchUpInside)

        contentView.addSubview(coverImageView)
        coverImageView.addSubview(imageShadeView)
        coverImageView.addSubview(statusLabel)
        coverImageView.addSubview(tripTitleLabel)
        coverImageView.addSubview(tripInfoLabel)
        contentView.addSubview(avatarImageView)
        contentView.addSubview(nameLabel)
        contentView.addSubview(messageButton)
        contentView.addSubview(applyButton)

        coverImageView.snp.makeConstraints { make in
            make.leading.trailing.top.equalToSuperview()
            make.height.equalTo(101)
        }

        imageShadeView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        statusLabel.snp.makeConstraints { make in
            make.leading.top.equalToSuperview().offset(8)
            make.width.equalTo(58)
            make.height.equalTo(20)
        }

        tripTitleLabel.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(10)
            make.bottom.equalTo(tripInfoLabel.snp.top).offset(-5)
        }

        tripInfoLabel.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(10)
            make.bottom.equalToSuperview().offset(-8)
        }

        avatarImageView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(10)
            make.top.equalTo(coverImageView.snp.bottom).offset(8)
            make.width.height.equalTo(20)
        }

        nameLabel.snp.makeConstraints { make in
            make.leading.equalTo(avatarImageView.snp.trailing).offset(7)
            make.centerY.equalTo(avatarImageView)
            make.trailing.lessThanOrEqualTo(applyButton.snp.leading).offset(-6)
        }

        applyButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-8)
            make.bottom.equalToSuperview().offset(-7)
            make.width.equalTo(84)
            make.height.equalTo(22)
        }

        messageButton.snp.makeConstraints { make in
            make.edges.equalTo(applyButton)
        }
    }

    private func configureActionButton(_ button: UIButton, title: String, backgroundColor: UIColor) {
        button.setTitle(title, for: .normal)
        button.setTitleColor(.black, for: .normal)
        button.titleLabel?.font = .monospacedSystemFont(ofSize: 8, weight: .bold)
        button.backgroundColor = backgroundColor
        button.layer.cornerRadius = 11
        button.layer.masksToBounds = true
    }

    private func resolvedImage(named name: String, fallback: String) -> UIImage? {
        if let localImage = LocalImageStore.image(from: name) {
            return localImage
        }
        return UIImage(named: name) ?? UIImage(named: fallback)
    }

    @objc private func handleMessage() {
        onMessage?()
    }

    @objc private func handleAvatar() {
        onAvatar?()
    }

    @objc private func handleApply() {
        onApply?()
    }
}

private final class HomeSuggestionCell: UICollectionViewCell {
    static let reuseIdentifier = "HomeSuggestionCell"

    private let imageView = UIImageView()
    private let themeContainerView = UIView()
    private let themeLabel = UILabel()
    private let moreButton = UIButton(type: .custom)
    private let captionLabel = UILabel()
    private var onMore: (() -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        imageView.image = nil
        themeLabel.text = nil
        captionLabel.text = nil
        moreButton.isHidden = true
        onMore = nil
    }

    func configure(
        with suggestion: HomeSuggestion,
        showsMoreButton: Bool,
        onMore: @escaping () -> Void
    ) {
        if let videoURL = LocalVideoStore.localVideoURL(from: suggestion.imageName) {
            imageView.image = VideoThumbnailGenerator.thumbnail(from: videoURL)
        } else if let localImage = LocalImageStore.image(from: suggestion.imageName) {
            imageView.image = localImage
        } else {
            imageView.image = UIImage(named: suggestion.imageName) ?? UIImage(named: "home_reaction_park")
        }
        themeLabel.text = "# \(suggestion.theme)"
        captionLabel.text = suggestion.caption
        moreButton.isHidden = !showsMoreButton
        self.onMore = showsMoreButton ? onMore : nil
    }

    private func setupView() {
        contentView.backgroundColor = UIColor(
            red: 240.0 / 255.0,
            green: 246.0 / 255.0,
            blue: 247.0 / 255.0,
            alpha: 1
        )
        contentView.layer.cornerRadius = 20
        contentView.layer.masksToBounds = true

        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 16

        themeContainerView.backgroundColor = UIColor(
            red: 231.0 / 255.0,
            green: 244.0 / 255.0,
            blue: 128.0 / 255.0,
            alpha: 1
        )
        themeContainerView.layer.cornerRadius = 13
        themeContainerView.layer.masksToBounds = true

        themeLabel.text = "# Theme"
        themeLabel.font = .monospacedSystemFont(ofSize: 10, weight: .regular)
        themeLabel.textColor = .black
        themeLabel.textAlignment = .center
        themeLabel.numberOfLines = 1
        themeLabel.setContentCompressionResistancePriority(.required, for: .horizontal)

        let moreImage = UIImage(
            systemName: "ellipsis",
            withConfiguration: UIImage.SymbolConfiguration(pointSize: 15, weight: .bold)
        )
        moreButton.setImage(moreImage, for: .normal)
        moreButton.tintColor = .black
        moreButton.addTarget(self, action: #selector(handleMore), for: .touchUpInside)

        captionLabel.font = .monospacedSystemFont(ofSize: 10, weight: .regular)
        captionLabel.textColor = .black
        captionLabel.numberOfLines = 2
        captionLabel.lineBreakMode = .byTruncatingTail
        captionLabel.setContentCompressionResistancePriority(.required, for: .vertical)
        captionLabel.setContentHuggingPriority(.required, for: .vertical)

        contentView.addSubview(imageView)
        contentView.addSubview(themeContainerView)
        themeContainerView.addSubview(themeLabel)
        contentView.addSubview(moreButton)
        contentView.addSubview(captionLabel)

        imageView.snp.makeConstraints { make in
            make.leading.trailing.top.equalToSuperview().inset(8)
            make.height.equalTo(imageView.snp.width).multipliedBy(180.0 / 140.0)
        }

        themeContainerView.snp.makeConstraints { make in
            make.leading.top.equalToSuperview().offset(12)
            make.height.equalTo(26)
        }

        themeLabel.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(12)
            make.centerY.equalToSuperview()
        }

        moreButton.snp.makeConstraints { make in
            make.trailing.equalTo(imageView).offset(-8)
            make.centerY.equalTo(themeContainerView)
            make.width.equalTo(32)
            make.height.equalTo(26)
        }

        captionLabel.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(8)
            make.top.equalTo(imageView.snp.bottom).offset(9)
            make.bottom.equalToSuperview().offset(-8)
        }
    }

    @objc private func handleMore() {
        onMore?()
    }
}
