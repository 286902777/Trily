import SnapKit
import UIKit

private struct OtherProfileEntryItem: Hashable {
    let id: UUID
    let type: EntryType
    let imageName: String
    let authorName: String
    let authorAvatarName: String
    let themeText: String
    let reactionCount: Int64
    let replyCount: Int64
    let isReacted: Bool
}

@MainActor
final class TrilyPublicProfileViewController: UIViewController, UICollectionViewDataSource {
    private let session: AppSession?
    private let name: String
    private let avatarImageName: String
    private let memberID: UUID?
    private let memberRepository: MemberRepository?
    private let entryRepository: EntryRepository?
    private let replyRepository: ReplyRepository?
    private let onLogOut: () -> Void
    private var fallbackCoreDataStack: CoreDataStack?
    private var fallbackSession: AppSession?
    private var fallbackMemberRepository: MemberRepository?
    private var fallbackEntryRepository: EntryRepository?
    private var fallbackReplyRepository: ReplyRepository?
    private var resolvedNoteRepository: NoteRepository?
    private var profileMember: MemberRecord?

    private let backgroundImageView = UIImageView(image: UIImage(named: "trily_page_background"))
    private let headerImageView = UIImageView()
    private let headerOverlayView = UIView()
    private let headerGradientLayer = CAGradientLayer()
    private let navigationBar = AppNavigationBar()
    private let moreButton = UIButton(type: .custom)
    private let avatarImageView = UIImageView()
    private let addButton = UIButton(type: .custom)
    private let nameLabel = UILabel()
    private let worksLabel = UILabel()
    private let fansLabel = UILabel()
    private let connectLabel = UILabel()
    private let bioLabel = UILabel()
    private let conversationButton = UIButton(type: .custom)
    private let entryTitleLabel = UILabel()
    private lazy var collectionView = UICollectionView(frame: .zero, collectionViewLayout: Self.makeLayout())
    private let emptyView = TEmptyView()
    private var entryReactionObserver: NSObjectProtocol?

    private var entries: [OtherProfileEntryItem] = []

    init(
        name: String = "Apien",
        avatarImageName: String = "home_avatar",
        memberID: UUID? = nil,
        session: AppSession? = nil,
        memberRepository: MemberRepository? = nil,
        entryRepository: EntryRepository? = nil,
        replyRepository: ReplyRepository? = nil,
        onLogOut: @escaping () -> Void = {}
    ) {
        self.session = session
        self.name = name
        self.avatarImageName = avatarImageName
        self.memberID = memberID
        self.memberRepository = memberRepository
        self.entryRepository = entryRepository
        self.replyRepository = replyRepository
        self.onLogOut = onLogOut
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override var preferredStatusBarStyle: UIStatusBarStyle {
        .lightContent
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        loadProfileMember()
        loadEntries()
        setupView()
        setupEntryReactionObserver()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadProfileMember()
        loadEntries()
        collectionView.reloadData()
        updateEmptyState()
        refreshProfileContent()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        headerGradientLayer.frame = headerOverlayView.bounds
    }

    deinit {
        if let entryReactionObserver {
            NotificationCenter.default.removeObserver(entryReactionObserver)
        }
    }

    private func setupView() {
        view.backgroundColor = .black
        setupBackground()
        setupHeaderBackground()
        setupNavigation()
        setupProfileHeader()
        setupStatsAndBio()
        setupEntryList()
        setupEmptyView()
        updateEmptyState()
    }

    private func setupBackground() {
        backgroundImageView.contentMode = .scaleAspectFill
        backgroundImageView.clipsToBounds = true
        view.addSubview(backgroundImageView)
        backgroundImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    private func setupHeaderBackground() {
        headerImageView.image = profileAvatarImage()
        headerImageView.backgroundColor = UIColor(red: 0.18, green: 0.22, blue: 0.12, alpha: 1)
        headerImageView.contentMode = .scaleAspectFill
        headerImageView.clipsToBounds = true

        headerOverlayView.backgroundColor = .clear
        headerGradientLayer.colors = [
            UIColor.white.withAlphaComponent(0).cgColor,
            UIColor.white.withAlphaComponent(0.96).cgColor
        ]
        headerGradientLayer.locations = [0, 1]
        headerGradientLayer.startPoint = CGPoint(x: 0.5, y: 0)
        headerGradientLayer.endPoint = CGPoint(x: 0.5, y: 1)
        headerOverlayView.layer.addSublayer(headerGradientLayer)

        view.addSubview(headerImageView)
        headerImageView.addSubview(headerOverlayView)

        headerImageView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
            make.height.equalTo(336)
        }

        headerOverlayView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    private func setupNavigation() {
        navigationBar.configure(
            title: "",
            showsBackButton: true,
            style: .lightTitle,
            onBack: { [weak self] in
                self?.navigationController?.popViewController(animated: true)
            }
        )

        moreButton.setImage(UIImage(named: "black_more")?.withRenderingMode(.alwaysOriginal), for: .normal)
        moreButton.imageView?.contentMode = .scaleAspectFit
        moreButton.backgroundColor = UIColor(white: 0.86, alpha: 0.72)
        moreButton.layer.cornerRadius = 20
        moreButton.addTarget(self, action: #selector(showMore), for: .touchUpInside)

        view.addSubview(navigationBar)
        view.addSubview(moreButton)

        navigationBar.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.top.equalTo(view.safeAreaLayoutGuide).offset(12)
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-20)
        }

        moreButton.snp.makeConstraints { make in
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-20)
            make.centerY.equalTo(navigationBar)
            make.width.height.equalTo(40)
        }
    }

    private func setupProfileHeader() {
        avatarImageView.image = profileAvatarImage()
        avatarImageView.backgroundColor = UIColor(red: 0.42, green: 0.62, blue: 0.54, alpha: 1)
        avatarImageView.contentMode = .scaleAspectFill
        avatarImageView.clipsToBounds = true
        avatarImageView.layer.cornerRadius = 33
        avatarImageView.layer.borderWidth = 2
        avatarImageView.layer.borderColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1).cgColor

        addButton.setTitle("+", for: .normal)
        addButton.setTitleColor(.black, for: .normal)
        addButton.titleLabel?.font = .monospacedSystemFont(ofSize: 18, weight: .bold)
        addButton.backgroundColor = .white
        addButton.layer.cornerRadius = 12
        addButton.addTarget(self, action: #selector(connectMember), for: .touchUpInside)

        nameLabel.text = profileDisplayName
        nameLabel.font = .monospacedSystemFont(ofSize: 20, weight: .bold)
        nameLabel.textColor = .black
        nameLabel.textAlignment = .center

        view.addSubview(avatarImageView)
        view.addSubview(addButton)
        view.addSubview(nameLabel)

        avatarImageView.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(26)
            make.centerX.equalToSuperview()
            make.width.height.equalTo(66)
        }

        addButton.snp.makeConstraints { make in
            make.centerX.equalTo(avatarImageView)
            make.bottom.equalTo(avatarImageView).offset(10)
            make.width.equalTo(34)
            make.height.equalTo(24)
        }

        nameLabel.snp.makeConstraints { make in
            make.top.equalTo(avatarImageView.snp.bottom).offset(20)
            make.centerX.equalToSuperview()
        }
    }

    private func setupStatsAndBio() {
        bioLabel.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        bioLabel.textColor = .black
        bioLabel.numberOfLines = 2

        conversationButton.setTitle("Chat", for: .normal)
        conversationButton.setTitleColor(.black, for: .normal)
        conversationButton.titleLabel?.font = .monospacedSystemFont(ofSize: 20, weight: .bold)
        conversationButton.setImage(UIImage(named: "other_conversation"), for: .normal)
        conversationButton.imageEdgeInsets = UIEdgeInsets(top: 0, left: -6, bottom: 0, right: 6)
        conversationButton.backgroundColor = UIColor.white.withAlphaComponent(0.78)
        conversationButton.layer.cornerRadius = 25
        conversationButton.layer.borderWidth = 1
        conversationButton.layer.borderColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1).cgColor
        conversationButton.addTarget(self, action: #selector(openConversation), for: .touchUpInside)

        [worksLabel, fansLabel, connectLabel].forEach {
            $0.textAlignment = .center
            $0.numberOfLines = 2
            view.addSubview($0)
        }
        view.addSubview(bioLabel)
        view.addSubview(conversationButton)

        fansLabel.snp.makeConstraints { make in
            make.top.equalTo(nameLabel.snp.bottom).offset(20)
            make.centerX.equalToSuperview()
            make.width.equalTo(104)
        }

        worksLabel.snp.makeConstraints { make in
            make.centerY.equalTo(fansLabel)
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.width.equalTo(92)
        }

        connectLabel.snp.makeConstraints { make in
            make.centerY.equalTo(fansLabel)
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-20)
            make.width.equalTo(92)
        }

        bioLabel.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.top.equalTo(fansLabel.snp.bottom).offset(48)
            make.trailing.lessThanOrEqualTo(conversationButton.snp.leading).offset(-18)
        }

        conversationButton.snp.makeConstraints { make in
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-20)
            make.centerY.equalTo(bioLabel)
            make.width.equalTo(118)
            make.height.equalTo(52)
        }

        refreshProfileContent()
    }

    private func setupEntryList() {
        entryTitleLabel.text = "Post"
        entryTitleLabel.font = .boldSystemFont(ofSize: 26)
        entryTitleLabel.textColor = .black

        collectionView.backgroundColor = .clear
        collectionView.alwaysBounceVertical = true
        collectionView.showsVerticalScrollIndicator = false
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(OtherProfileEntryCell.self, forCellWithReuseIdentifier: OtherProfileEntryCell.reuseIdentifier)

        view.addSubview(entryTitleLabel)
        view.addSubview(collectionView)

        entryTitleLabel.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.top.equalTo(bioLabel.snp.bottom).offset(48)
        }

        collectionView.snp.makeConstraints { make in
            make.leading.trailing.bottom.equalToSuperview()
            make.top.equalTo(entryTitleLabel.snp.bottom).offset(8)
        }
    }

    private func setupEmptyView() {
        view.addSubview(emptyView)
        emptyView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.top.bottom.equalTo(collectionView)
        }
    }

    private func updateEmptyState() {
        let isEmpty = entries.isEmpty
        emptyView.isHidden = !isEmpty
        collectionView.isHidden = isEmpty
    }

    private func loadEntries() {
        guard let repositories = activeRepositories() else {
            entries = []
            return
        }

        let targetID = profileMember?.id ?? memberID ?? resolvedMemberID()
        guard let targetID else {
            entries = []
            return
        }

        let records = (try? repositories.entry.fetchEntries(authorID: targetID)) ?? []
        let currentMemberID = activeSession(memberRepository: repositories.member)?.currentMember?.id
        entries = records.map { record in
            OtherProfileEntryItem(
                id: record.id,
                type: record.type,
                imageName: record.imageName,
                authorName: profileDisplayName,
                authorAvatarName: profileAvatarName,
                themeText: "# \(record.theme)",
                reactionCount: record.reactionCount,
                replyCount: record.replyCount,
                isReacted: currentMemberID.map { currentMemberID in
                    (try? repositories.entry.isEntryReacted(entryID: record.id, memberID: currentMemberID)) ?? false
                } ?? false
            )
        }
    }

    private func setupEntryReactionObserver() {
        entryReactionObserver = NotificationCenter.default.addObserver(
            forName: .trilyEntryReactionChanged,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.loadEntries()
                self?.collectionView.reloadData()
                self?.refreshProfileContent()
            }
        }
    }

    private func loadProfileMember() {
        guard let repositories = activeRepositories() else { return }

        if let memberID, let object = try? repositories.member.member(id: memberID) {
            profileMember = repositories.member.record(from: object)
            return
        }

        guard let object = try? repositories.member.member(displayName: name) else { return }
        profileMember = repositories.member.record(from: object)
    }

    private func resolvedMemberID() -> UUID? {
        guard let repositories = activeRepositories(),
              let object = try? repositories.member.member(displayName: name) else {
            return nil
        }
        return repositories.member.record(from: object).id
    }

    private func activeRepositories() -> (member: MemberRepository, entry: EntryRepository, reply: ReplyRepository)? {
        if let memberRepository, let entryRepository, let replyRepository {
            return (memberRepository, entryRepository, replyRepository)
        }

        if let fallbackMemberRepository, let fallbackEntryRepository, let fallbackReplyRepository {
            return (fallbackMemberRepository, fallbackEntryRepository, fallbackReplyRepository)
        }

        let stack = CoreDataStack()
        fallbackCoreDataStack = stack
        fallbackMemberRepository = MemberRepository(context: stack.viewContext)
        fallbackEntryRepository = EntryRepository(context: stack.viewContext)
        fallbackReplyRepository = ReplyRepository(context: stack.viewContext)

        guard let fallbackMemberRepository, let fallbackEntryRepository, let fallbackReplyRepository else { return nil }
        return (fallbackMemberRepository, fallbackEntryRepository, fallbackReplyRepository)
    }

    private func activeSession(memberRepository: MemberRepository) -> AppSession? {
        if let session { return session }
        if let fallbackSession { return fallbackSession }

        let restoredSession = AppSession()
        guard let memberID = restoredSession.persistedMemberID,
              let object = try? memberRepository.member(id: memberID) else {
            return nil
        }
        restoredSession.currentMember = memberRepository.record(from: object)
        fallbackSession = restoredSession
        return restoredSession
    }

    private func activeNoteRepository(memberRepository: MemberRepository) -> NoteRepository {
        if let resolvedNoteRepository {
            return resolvedNoteRepository
        }
        let repository = NoteRepository(context: memberRepository.managedObjectContext)
        resolvedNoteRepository = repository
        return repository
    }

    private func openEntry(_ item: OtherProfileEntryItem) {
        guard let repositories = activeRepositories(),
              let activeSession = activeSession(memberRepository: repositories.member),
              let entry = try? repositories.entry.fetchEntry(id: item.id) else {
            return
        }

        let controller: UIViewController
        switch entry.type {
        case .video:
            controller = TrilyVideoPlayerViewController(
                entryID: entry.id,
                videoURL: LocalVideoStore.localVideoURL(from: entry.imageName),
                fallbackImageName: entry.imageName,
                caption: entry.content,
                authorID: entry.authorID,
                session: activeSession,
                memberRepository: repositories.member,
                entryRepository: repositories.entry,
                replyRepository: repositories.reply,
                onLogOut: onLogOut
            )
        case .dynamic:
            controller = TrilyJourneyDetailViewController(
                entryID: entry.id,
                session: activeSession,
                memberRepository: repositories.member,
                entryRepository: repositories.entry,
                replyRepository: repositories.reply,
                onLogIn: onLogOut
            )
        }
        controller.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(controller, animated: true)
    }

    private var profileDisplayName: String {
        let displayName = profileMember?.displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        return displayName?.isEmpty == false ? displayName ?? name : name
    }

    private var profileBio: String {
        let bio = profileMember?.bio.trimmingCharacters(in: .whitespacesAndNewlines)
        if profileMember != nil {
            return bio ?? ""
        }
        return "Life is a journey, embrace it."
    }

    private var profileAvatarName: String {
        let storedAvatarName = profileMember?.avatarName.trimmingCharacters(in: .whitespacesAndNewlines)
        return storedAvatarName?.isEmpty == false ? storedAvatarName ?? avatarImageName : avatarImageName
    }

    private func profileAvatarImage() -> UIImage? {
        UIImage(named: profileAvatarName)
            ?? LocalImageStore.image(from: profileAvatarName)
            ?? UIImage(named: "home_avatar")
    }

    private func profileStats() -> (works: String, fans: String, connect: String) {
        let worksText = "\(entries.count)"
        guard let targetID = profileMember?.id ?? memberID,
              let repositories = activeRepositories(),
              let stats = try? repositories.member.profileStats(for: targetID) else {
            return (worksText, "0", "0")
        }

        return (worksText, "\(stats.connectorCount)", "\(stats.connectedCount)")
    }

    private func refreshProfileContent() {
        let stats = profileStats()
        headerImageView.image = profileAvatarImage()
        avatarImageView.image = profileAvatarImage()
        nameLabel.text = profileDisplayName
        worksLabel.attributedText = statText(value: stats.works, title: "Works")
        fansLabel.attributedText = statText(value: stats.fans, title: "Fans")
        connectLabel.attributedText = statText(value: stats.connect, title: "Follow")
        bioLabel.text = profileBio
        refreshConnectButton()
    }

    private func refreshConnectButton() {
        guard let repositories = activeRepositories(),
              let activeSession = activeSession(memberRepository: repositories.member),
              let currentMemberID = activeSession.currentMember?.id,
              let targetMemberID = profileMember?.id ?? memberID ?? resolvedMemberID(),
              currentMemberID != targetMemberID else {
            addButton.isHidden = true
            return
        }
        addButton.isHidden = false
        let isConnected = (try? repositories.member.isConnected(
            currentMemberID: currentMemberID,
            targetMemberID: targetMemberID
        )) ?? false
        addButton.setTitle(isConnected ? "✓" : "+", for: .normal)
    }

    private static func makeLayout() -> UICollectionViewLayout {
        let itemSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1),
            heightDimension: .absolute(274)
        )
        let item = NSCollectionLayoutItem(layoutSize: itemSize)
        let group = NSCollectionLayoutGroup.vertical(layoutSize: itemSize, subitems: [item])
        let section = NSCollectionLayoutSection(group: group)
        section.interGroupSpacing = 16
        section.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 20, bottom: 24, trailing: 20)
        return UICollectionViewCompositionalLayout(section: section)
    }

    private func statText(value: String, title: String) -> NSAttributedString {
        let text = "\(value)\n\(title)"
        let attributed = NSMutableAttributedString(
            string: text,
            attributes: [
                .font: UIFont.monospacedSystemFont(ofSize: 14, weight: .regular),
                .foregroundColor: UIColor.black
            ]
        )
        attributed.addAttributes(
            [.font: UIFont.monospacedSystemFont(ofSize: 20, weight: .bold)],
            range: (text as NSString).range(of: value)
        )
        return attributed
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        entries.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: OtherProfileEntryCell.reuseIdentifier,
            for: indexPath
        ) as? OtherProfileEntryCell else {
            return UICollectionViewCell()
        }
        cell.configure(with: entries[indexPath.item]) { [weak self] in
            self?.showMore()
        }
        return cell
    }

    @objc private func showMore() {
        guard let repositories = activeRepositories(),
              let activeSession = activeSession(memberRepository: repositories.member) else { return }
        guard GuestAccessGuard.allow(
            session: activeSession,
            presenting: self,
            onLogIn: onLogOut
        ) else { return }

        let controller = TrilyModerationActionsViewController(
            currentMemberID: activeSession.currentMember?.id,
            targetMemberID: profileMember?.id ?? memberID ?? resolvedMemberID(),
            memberRepository: repositories.member,
            onShielded: { [weak self] in
                self?.navigationController?.popViewController(animated: true)
            }
        )
        controller.modalPresentationStyle = .overFullScreen
        controller.modalTransitionStyle = .crossDissolve
        present(controller, animated: true)
    }

    @objc private func connectMember() {
        guard let repositories = activeRepositories(),
              let activeSession = activeSession(memberRepository: repositories.member) else { return }
        guard GuestAccessGuard.allow(
            session: activeSession,
            presenting: self,
            onLogIn: onLogOut
        ) else { return }
        guard
              let currentMemberID = activeSession.currentMember?.id,
              let targetMemberID = profileMember?.id ?? memberID ?? resolvedMemberID(),
              currentMemberID != targetMemberID else { return }

        performLoadingOperation(note: "Updating connect...") { [weak self] in
            guard let self else { return }
            do {
                let isConnected = try repositories.member.isConnected(
                    currentMemberID: currentMemberID,
                    targetMemberID: targetMemberID
                )
                if isConnected {
                    try repositories.member.disconnectMember(currentMemberID: currentMemberID, targetMemberID: targetMemberID)
                } else {
                    try repositories.member.createRelation(from: currentMemberID, to: targetMemberID, type: .connect)
                }
                refreshProfileContent()
            } catch {
                showToast(title: "Follow", note: "Unable to update this relationship.")
            }
        }
    }

    @objc private func openConversation() {
        guard let repositories = activeRepositories(),
              let activeSession = activeSession(memberRepository: repositories.member),
              let currentMemberID = activeSession.currentMember?.id,
              let targetMemberID = profileMember?.id ?? memberID ?? resolvedMemberID(),
              targetMemberID != currentMemberID else {
            showToast(title: "Conversation", note: "Unable to open this conversation.")
            return
        }

        let noteRepository = activeNoteRepository(memberRepository: repositories.member)
        guard (try? repositories.member.isBlocked(
            currentMemberID: currentMemberID,
            targetMemberID: targetMemberID
        )) != true else {
            showToast(title: "Conversation", note: "This member is in your blacklist.")
            return
        }
        guard (try? repositories.member.hasReciprocalConnection(
            between: currentMemberID,
            and: targetMemberID
        )) == true else {
            showToast(title: "Conversation", note: "Follow each other before starting a conversation.")
            return
        }
        guard let thread = try? noteRepository.findOrCreateThread(
            currentMemberID: currentMemberID,
            otherMemberID: targetMemberID
        ) else {
            showToast(title: "Conversation", note: "Unable to open this conversation.")
            return
        }

        let controller = TrilyChatViewController(
            threadID: thread.id,
            otherMemberID: targetMemberID,
            session: activeSession,
            memberRepository: repositories.member,
            entryRepository: repositories.entry,
            replyRepository: repositories.reply,
            noteRepository: noteRepository,
            onLogOut: onLogOut
        )
        controller.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(controller, animated: true)
    }
}

extension TrilyPublicProfileViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard entries.indices.contains(indexPath.item) else { return }
        collectionView.deselectItem(at: indexPath, animated: true)
        openEntry(entries[indexPath.item])
    }
}

private final class OtherProfileEntryCell: UICollectionViewCell {
    static let reuseIdentifier = "OtherProfileEntryCell"

    private let cardView = UIView()
    private let headerAvatarImageView = UIImageView(image: UIImage(named: "home_avatar"))
    private let authorLabel = UILabel()
    private let moreButton = UIButton(type: .custom)
    private let imageView = UIImageView()
    private let reactionPill = OtherProfileMetricPill(imageName: "reaction_un")
    private let replyPill = OtherProfileMetricPill(imageName: "conversation_cell_c")
    private let themeLabel = UILabel()
    private var onMoreTapped: (() -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        onMoreTapped = nil
    }

    func configure(with item: OtherProfileEntryItem, onMoreTapped: @escaping () -> Void) {
        if let videoURL = LocalVideoStore.localVideoURL(from: item.imageName) {
            imageView.image = VideoThumbnailGenerator.thumbnail(from: videoURL)
        } else if let localImage = LocalImageStore.image(from: item.imageName) {
            imageView.image = localImage
        } else {
            imageView.image = UIImage(named: item.imageName)
        }
        authorLabel.text = item.authorName
        headerAvatarImageView.image = UIImage(named: item.authorAvatarName)
            ?? LocalImageStore.image(from: item.authorAvatarName)
            ?? UIImage(named: "home_avatar")
        reactionPill.configure(text: "\(item.reactionCount)", imageName: item.isReacted ? "reaction" : "reaction_un")
        replyPill.configure(text: "\(item.replyCount)")
        themeLabel.text = item.themeText
        self.onMoreTapped = onMoreTapped
    }

    private func setupView() {
        contentView.backgroundColor = .clear

        cardView.backgroundColor = UIColor(red: 253 / 255, green: 254 / 255, blue: 240 / 255, alpha: 1)
        cardView.layer.cornerRadius = 18
        cardView.layer.borderWidth = 1
        cardView.layer.borderColor = UIColor(red: 241 / 255, green: 248 / 255, blue: 180 / 255, alpha: 1).cgColor

        headerAvatarImageView.contentMode = .scaleAspectFill
        headerAvatarImageView.clipsToBounds = true
        headerAvatarImageView.layer.cornerRadius = 16
        headerAvatarImageView.layer.borderWidth = 1
        headerAvatarImageView.layer.borderColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1).cgColor

        authorLabel.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        authorLabel.textColor = .black

        moreButton.setImage(UIImage(named: "black_more")?.withRenderingMode(.alwaysOriginal), for: .normal)
        moreButton.imageView?.contentMode = .scaleAspectFit
        moreButton.addTarget(self, action: #selector(handleMoreTapped), for: .touchUpInside)

        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.backgroundColor = UIColor(red: 0.31, green: 0.46, blue: 0.24, alpha: 1)
        imageView.layer.cornerRadius = 12

        themeLabel.font = .monospacedSystemFont(ofSize: 13, weight: .regular)
        themeLabel.textColor = .black

        contentView.addSubview(cardView)
        cardView.addSubview(headerAvatarImageView)
        cardView.addSubview(authorLabel)
        cardView.addSubview(moreButton)
        cardView.addSubview(imageView)
        cardView.addSubview(reactionPill)
        cardView.addSubview(replyPill)
        cardView.addSubview(themeLabel)

        cardView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        headerAvatarImageView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(12)
            make.top.equalToSuperview().offset(14)
            make.width.height.equalTo(32)
        }

        authorLabel.snp.makeConstraints { make in
            make.leading.equalTo(headerAvatarImageView.snp.trailing).offset(12)
            make.centerY.equalTo(headerAvatarImageView)
            make.trailing.lessThanOrEqualTo(moreButton.snp.leading).offset(-12)
        }

        moreButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-12)
            make.centerY.equalTo(headerAvatarImageView)
            make.width.height.equalTo(32)
        }

        imageView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(12)
            make.top.equalTo(headerAvatarImageView.snp.bottom).offset(14)
            make.height.equalTo(170)
        }

        replyPill.snp.makeConstraints { make in
            make.trailing.equalTo(imageView).offset(-10)
            make.bottom.equalTo(imageView).offset(-10)
            make.height.equalTo(34)
        }

        reactionPill.snp.makeConstraints { make in
            make.trailing.equalTo(replyPill.snp.leading).offset(-8)
            make.centerY.equalTo(replyPill)
            make.height.equalTo(34)
            make.leading.greaterThanOrEqualTo(imageView).offset(10)
        }

        themeLabel.snp.makeConstraints { make in
            make.leading.equalTo(imageView)
            make.trailing.lessThanOrEqualTo(imageView)
            make.top.equalTo(imageView.snp.bottom).offset(10)
        }
    }

    @objc private func handleMoreTapped() {
        onMoreTapped?()
    }
}

private final class OtherProfileMetricPill: UIView {
    private let imageView = UIImageView()
    private let label = UILabel()
    private let contentStackView = UIStackView()

    init(imageName: String) {
        super.init(frame: .zero)
        imageView.image = UIImage(named: imageName)
        setupView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(text: String, imageName: String? = nil) {
        label.text = text
        if let imageName {
            imageView.image = UIImage(named: imageName)?.withRenderingMode(.alwaysOriginal)
        }
    }

    private func setupView() {
        backgroundColor = .white
        layer.cornerRadius = 17
        layer.masksToBounds = true

        imageView.contentMode = .scaleAspectFit

        label.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        label.textColor = UIColor(red: 0.24, green: 0.24, blue: 0.24, alpha: 1)
        label.setContentHuggingPriority(.required, for: .horizontal)
        label.setContentCompressionResistancePriority(.required, for: .horizontal)

        contentStackView.axis = .horizontal
        contentStackView.alignment = .center
        contentStackView.spacing = 5

        addSubview(contentStackView)
        contentStackView.addArrangedSubview(imageView)
        contentStackView.addArrangedSubview(label)

        contentStackView.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.leading.trailing.equalToSuperview().inset(9)
        }

        imageView.snp.makeConstraints { make in
            make.width.height.equalTo(22)
        }
    }
}
