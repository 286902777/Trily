import SnapKit
import UIKit

@MainActor
final class TrilyJourneyDetailViewController: UIViewController {
    private let entryID: UUID?
    private let session: AppSession?
    private let memberRepository: MemberRepository?
    private let entryRepository: EntryRepository?
    private let replyRepository: ReplyRepository?
    private let onLogIn: () -> Void

    private var imageNames: [String]
    private var caption: String
    private var authorName: String
    private var authorAvatarName: String
    private var theme: String
    private var reactionCount: String
    private var isReacted: Bool
    private var isOwnEntry: Bool
    private var entry: EntryRecord?

    private let backgroundImageView = UIImageView(image: UIImage(named: "trily_page_background"))
    private let navigationBar = AppNavigationBar()
    private let moreButton = UIButton(type: .custom)
    private let inputBarView = UIView()
    private let noteTextField = UITextField()
    private let sendButton = UIButton(type: .custom)
    private lazy var collectionView = UICollectionView(
        frame: .zero,
        collectionViewLayout: Self.makeLayout()
    )
    private let repliesEmptyView = TEmptyView()
    private var repliesEmptyCenterYConstraint: Constraint?
    private var keyboardAvoidanceManager: KeyboardAvoidanceManager?
    private var entryReactionObserver: NSObjectProtocol?

    private var replies: [DynamicReply] = []

    init(
        entryID: UUID,
        session: AppSession,
        memberRepository: MemberRepository,
        entryRepository: EntryRepository,
        replyRepository: ReplyRepository,
        onLogIn: @escaping () -> Void
    ) {
        self.entryID = entryID
        self.session = session
        self.memberRepository = memberRepository
        self.entryRepository = entryRepository
        self.replyRepository = replyRepository
        self.onLogIn = onLogIn
        self.imageNames = []
        self.caption = ""
        self.authorName = ""
        self.authorAvatarName = "home_avatar"
        self.theme = "Theme"
        self.reactionCount = "0"
        self.isReacted = false
        self.isOwnEntry = false
        super.init(nibName: nil, bundle: nil)
    }

    init(
        imageNames: [String],
        caption: String,
        authorName: String,
        reactionCount: String = "1.2k",
        isOwnEntry: Bool = false
    ) {
        self.entryID = nil
        self.session = nil
        self.memberRepository = nil
        self.entryRepository = nil
        self.replyRepository = nil
        self.onLogIn = {}
        self.imageNames = Array(imageNames.prefix(3))
        self.caption = caption
        self.authorName = authorName
        self.authorAvatarName = "home_avatar"
        self.theme = "Theme"
        self.reactionCount = reactionCount
        self.isReacted = false
        self.isOwnEntry = isOwnEntry
        super.init(nibName: nil, bundle: nil)
    }

    init(
        imageName: String,
        caption: String,
        authorName: String,
        reactionCount: String = "1.2k",
        isOwnEntry: Bool = false
    ) {
        self.entryID = nil
        self.session = nil
        self.memberRepository = nil
        self.entryRepository = nil
        self.replyRepository = nil
        self.onLogIn = {}
        self.imageNames = [imageName]
        self.caption = caption
        self.authorName = authorName
        self.authorAvatarName = "home_avatar"
        self.theme = "Theme"
        self.reactionCount = reactionCount
        self.isReacted = false
        self.isOwnEntry = isOwnEntry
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
        loadDatabaseData()
        setupView()
        setupEntryReactionObserver()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        updateRepliesEmptyLayout()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadDatabaseData()
        collectionView.reloadData()
        updateRepliesEmptyState()
    }

    deinit {
        if let entryReactionObserver {
            NotificationCenter.default.removeObserver(entryReactionObserver)
        }
    }

    private func setupView() {
        view.backgroundColor = .white
        setupBackground()
        setupCollectionView()
        setupNavigation()
        setupInputBar()
        setupRepliesEmptyView()
        updateRepliesEmptyState()
    }

    private func setupBackground() {
        backgroundImageView.contentMode = .scaleAspectFill
        backgroundImageView.clipsToBounds = true

        view.addSubview(backgroundImageView)
        backgroundImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    private func setupCollectionView() {
        collectionView.backgroundColor = .clear
        collectionView.alwaysBounceVertical = true
        collectionView.showsVerticalScrollIndicator = false
        collectionView.keyboardDismissMode = .interactive
        collectionView.contentInsetAdjustmentBehavior = .never
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(DynamicDetailHeaderCell.self, forCellWithReuseIdentifier: DynamicDetailHeaderCell.reuseIdentifier)
        collectionView.register(DynamicReplyCell.self, forCellWithReuseIdentifier: DynamicReplyCell.reuseIdentifier)

        view.addSubview(collectionView)
        collectionView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    private func setupRepliesEmptyView() {
        repliesEmptyView.setImageCenterYOffset(0)
        view.addSubview(repliesEmptyView)
        repliesEmptyView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(160)
            repliesEmptyCenterYConstraint = make.centerY.equalTo(view.snp.top).constraint
        }
    }

    private func setupNavigation() {
        navigationBar.configure(
            title: "",
            showsBackButton: true,
            style: .darkTitle,
            onBack: { [weak self] in
                self?.navigationController?.popViewController(animated: true)
            }
        )

        moreButton.setImage(UIImage(named: "artboard_04")?.withRenderingMode(.alwaysOriginal), for: .normal)
        moreButton.isHidden = isOwnEntry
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

    private func setupInputBar() {
        inputBarView.backgroundColor = UIColor(
            red: 242.0 / 255.0,
            green: 199.0 / 255.0,
            blue: 1,
            alpha: 1
        )
        inputBarView.layer.cornerRadius = 27
        inputBarView.layer.masksToBounds = true

        noteTextField.attributedPlaceholder = NSAttributedString(
            string: "Say something",
            attributes: [
                .foregroundColor: UIColor.black.withAlphaComponent(0.5),
                .font: UIFont.monospacedSystemFont(ofSize: 14, weight: .regular)
            ]
        )
        noteTextField.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        noteTextField.textColor = .black
        noteTextField.tintColor = .black
        noteTextField.enableKeyboardDismissal(returnKeyType: .send)
        noteTextField.addTarget(self, action: #selector(handleCommentInputEditing), for: .editingDidBegin)
        noteTextField.addTarget(self, action: #selector(sendReply), for: .editingDidEndOnExit)

        sendButton.setImage(UIImage(named: "send"), for: .normal)
        sendButton.addTarget(self, action: #selector(sendReply), for: .touchUpInside)

        view.addSubview(inputBarView)
        inputBarView.addSubview(noteTextField)
        inputBarView.addSubview(sendButton)

        var bottomConstraint: Constraint?
        inputBarView.snp.makeConstraints { make in
            make.leading.trailing.equalTo(view.safeAreaLayoutGuide).inset(20)
            bottomConstraint = make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-24).constraint
            make.height.equalTo(54)
        }

        if let bottomConstraint {
            keyboardAvoidanceManager = KeyboardAvoidanceManager(
                hostView: view,
                bottomConstraint: bottomConstraint,
                restingOffset: -24
            )
        }

        noteTextField.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(16)
            make.trailing.equalTo(sendButton.snp.leading).offset(-12)
            make.centerY.equalToSuperview()
        }

        sendButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-16)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(30)
        }
    }

    private static func makeLayout() -> UICollectionViewLayout {
        UICollectionViewCompositionalLayout { sectionIndex, _ in
            let height: NSCollectionLayoutDimension = sectionIndex == 0 ? .estimated(760) : .absolute(82)
            let itemSize = NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1),
                heightDimension: height
            )
            let item = NSCollectionLayoutItem(layoutSize: itemSize)
            let group = NSCollectionLayoutGroup.vertical(layoutSize: itemSize, subitems: [item])
            let section = NSCollectionLayoutSection(group: group)
            section.interGroupSpacing = sectionIndex == 0 ? 0 : 22
            section.contentInsets = sectionIndex == 0
                ? NSDirectionalEdgeInsets(top: 0, leading: 0, bottom: 22, trailing: 0)
                : NSDirectionalEdgeInsets(top: 0, leading: 20, bottom: 140, trailing: 20)
            return section
        }
    }

    @objc private func showMore() {
        guard let targetMemberID = entry?.authorID else { return }
        presentReportAction(targetMemberID: targetMemberID, shouldCloseDetail: true)
    }

    private func presentReportAction(targetMemberID: UUID, shouldCloseDetail: Bool = false) {
        guard GuestAccessGuard.allow(
            session: session,
            presenting: self,
            onLogIn: onLogIn
        ) else { return }

        let controller = TrilyModerationActionsViewController(
            currentMemberID: session?.currentMember?.id,
            targetMemberID: targetMemberID,
            memberRepository: memberRepository,
            onShielded: { [weak self] in
                guard let self else { return }
                if shouldCloseDetail {
                    self.navigationController?.popViewController(animated: true)
                } else {
                    self.loadDatabaseData()
                    self.collectionView.reloadSections(IndexSet(integer: 1))
                    self.updateRepliesEmptyState()
                }
            }
        )
        controller.modalPresentationStyle = .overFullScreen
        controller.modalTransitionStyle = .crossDissolve
        present(controller, animated: true)
    }

    @objc private func sendReply() {
        guard GuestAccessGuard.allow(
            session: session,
            presenting: self,
            onLogIn: onLogIn
        ) else { return }

        let note = noteTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !note.isEmpty else { return }

        let indexPath = IndexPath(item: replies.count, section: 1)
        let reply = createReply(note: note)
        replies.append(reply)
        noteTextField.text = nil
        updateRepliesEmptyState()

        collectionView.performBatchUpdates {
            collectionView.insertItems(at: [indexPath])
        } completion: { [weak self] _ in
            self?.collectionView.scrollToItem(at: indexPath, at: .bottom, animated: true)
        }
    }

    @objc private func handleCommentInputEditing() {
        guard session?.currentMember?.isGuest == true else { return }
        noteTextField.resignFirstResponder()
        _ = GuestAccessGuard.allow(
            session: session,
            presenting: self,
            onLogIn: onLogIn
        )
    }

    private func updateRepliesEmptyState() {
        let isEmpty = replies.isEmpty
        guard isEmpty else {
            repliesEmptyView.isHidden = true
            return
        }

        repliesEmptyView.isHidden = true

        DispatchQueue.main.async { [weak self] in
            guard let self, self.replies.isEmpty else { return }
            self.collectionView.layoutIfNeeded()
            self.updateRepliesEmptyLayout()
        }
    }

    private func loadDatabaseData() {
        guard let entryID,
              let entryRepository,
              let memberRepository,
              let replyRepository else {
            return
        }

        guard let entry = try? entryRepository.fetchEntry(id: entryID) else {
            return
        }

        self.entry = entry
        imageNames = Array(LocalImageStore.entryImageIdentifiers(from: entry.imageName).prefix(3))
        caption = entry.content
        theme = entry.theme
        reactionCount = "\(entry.reactionCount)"
        if let currentMemberID = session?.currentMember?.id {
            isReacted = (try? entryRepository.isEntryReacted(entryID: entry.id, memberID: currentMemberID)) ?? false
        } else {
            isReacted = false
        }
        isOwnEntry = entry.authorID == session?.currentMember?.id

        if let authorObject = try? memberRepository.member(id: entry.authorID) {
            let author = memberRepository.record(from: authorObject)
            authorName = author.displayName
            authorAvatarName = author.avatarName
        }

        let blockedMemberIDs: Set<UUID>
        if let currentMemberID = session?.currentMember?.id {
            blockedMemberIDs = (try? memberRepository.blockedMemberIDs(for: currentMemberID)) ?? []
        } else {
            blockedMemberIDs = []
        }
        let replyRecords = (try? replyRepository.fetchReplies(
            entryID: entryID,
            excludingAuthorIDs: blockedMemberIDs
        )) ?? []
        replies = replyRecords.map { record in
            let member = (try? memberRepository.member(id: record.authorID)).map(memberRepository.record(from:))
            return DynamicReply(
                authorID: record.authorID,
                authorName: member?.displayName ?? "Apien",
                avatarName: member?.avatarName ?? "home_avatar",
                note: record.content,
                isOwn: record.authorID == session?.currentMember?.id
            )
        }
    }

    private func setupEntryReactionObserver() {
        entryReactionObserver = NotificationCenter.default.addObserver(
            forName: .trilyEntryReactionChanged,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            Task { @MainActor [weak self] in
                guard let self,
                      let state = notification.object as? EntryReactionState,
                      state.entryID == self.entryID else { return }
                self.updateReactionDisplay(with: state)
            }
        }
    }

    private func toggleReaction() {
        guard GuestAccessGuard.allow(
            session: session,
            presenting: self,
            onLogIn: onLogIn
        ) else { return }

        guard let entryID,
              let memberID = session?.currentMember?.id,
              let entryRepository else {
            ToastManager.shared.show(note: "Please log in first.", in: self.view)
            return
        }

        do {
            let state = try entryRepository.toggleEntryReaction(entryID: entryID, memberID: memberID)
            updateReactionDisplay(with: state)
            NotificationCenter.default.post(name: .trilyEntryReactionChanged, object: state)
        } catch {
            ToastManager.shared.show(note: "Unable to update the reaction right now.", in: self.view)
        }
    }

    private func updateReactionDisplay(with state: EntryReactionState) {
        reactionCount = "\(state.reactionCount)"
        isReacted = state.isReacted

        let headerIndexPath = IndexPath(item: 0, section: 0)
        guard let cell = collectionView.cellForItem(at: headerIndexPath) as? DynamicDetailHeaderCell else {
            return
        }
        cell.updateReaction(reactionCount: reactionCount, isReacted: isReacted)
    }

    private func createReply(note: String) -> DynamicReply {
        guard let entryID,
              let currentMember = session?.currentMember,
              let replyRepository else {
            return DynamicReply(
                authorID: session?.currentMember?.id,
                authorName: "You",
                avatarName: session?.currentMember?.avatarName ?? "home_avatar",
                note: note,
                isOwn: true
            )
        }

        let record = try? replyRepository.createReply(
            entryID: entryID,
            authorID: currentMember.id,
            content: note
        )
        return DynamicReply(
            authorID: record?.authorID ?? currentMember.id,
            authorName: currentMember.displayName.isEmpty ? "You" : currentMember.displayName,
            avatarName: currentMember.avatarName,
            note: record?.content ?? note,
            isOwn: true
        )
    }

    private func updateRepliesEmptyLayout() {
        guard replies.isEmpty,
              let headerCell = collectionView.cellForItem(at: IndexPath(item: 0, section: 0)) as? DynamicDetailHeaderCell else {
            return
        }
        let repliesTop = headerCell.repliesTitleLabel.convert(
            headerCell.repliesTitleLabel.bounds,
            to: view
        ).maxY
        let repliesBottom = inputBarView.frame.minY - 12
        guard repliesBottom > repliesTop else { return }
        repliesEmptyCenterYConstraint?.update(offset: (repliesTop + repliesBottom) / 2)
        repliesEmptyView.isHidden = false
    }

    private func openReplyAuthorProfile(_ reply: DynamicReply) {
        guard !reply.isOwn,
              let authorID = reply.authorID,
              authorID != session?.currentMember?.id else {
            return
        }

        let controller = TrilyPublicProfileViewController(
            name: reply.authorName,
            avatarImageName: reply.avatarName,
            memberID: authorID,
            session: session,
            memberRepository: memberRepository,
            entryRepository: entryRepository,
            replyRepository: replyRepository
        )
        controller.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(controller, animated: true)
    }

    private func openEntryAuthorProfile() {
        guard !isOwnEntry,
              let authorID = entry?.authorID,
              authorID != session?.currentMember?.id else {
            return
        }

        let controller = TrilyPublicProfileViewController(
            name: authorName,
            avatarImageName: authorAvatarName,
            memberID: authorID,
            session: session,
            memberRepository: memberRepository,
            entryRepository: entryRepository,
            replyRepository: replyRepository
        )
        controller.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(controller, animated: true)
    }

}

extension TrilyJourneyDetailViewController: UICollectionViewDelegate {
    func collectionView(
        _ collectionView: UICollectionView,
        willDisplay cell: UICollectionViewCell,
        forItemAt indexPath: IndexPath
    ) {
        guard indexPath.section == 0, replies.isEmpty else { return }
        DispatchQueue.main.async { [weak self] in
            self?.updateRepliesEmptyLayout()
        }
    }
}

extension TrilyJourneyDetailViewController: UICollectionViewDataSource {
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        2
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        section == 0 ? 1 : replies.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if indexPath.section == 0 {
            guard let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: DynamicDetailHeaderCell.reuseIdentifier,
                for: indexPath
            ) as? DynamicDetailHeaderCell else {
                return UICollectionViewCell()
            }
            let onAvatarTapped: (() -> Void)?
            if !isOwnEntry, entry?.authorID != nil {
                onAvatarTapped = { [weak self] in
                    self?.openEntryAuthorProfile()
                }
            } else {
                onAvatarTapped = nil
            }
            cell.configure(
                imageNames: imageNames,
                caption: caption,
                authorName: authorName,
                avatarName: authorAvatarName,
                theme: theme,
                reactionCount: reactionCount,
                isReacted: isReacted,
                onReactionTapped: { [weak self] in
                    self?.toggleReaction()
                },
                onAvatarTapped: onAvatarTapped
            )
            return cell
        }

        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: DynamicReplyCell.reuseIdentifier,
            for: indexPath
        ) as? DynamicReplyCell else {
            return UICollectionViewCell()
        }
        let reply = replies[indexPath.item]
        cell.configure(
            with: reply,
            onAvatarTapped: { [weak self] in
                self?.openReplyAuthorProfile(reply)
            },
            onMoreTapped: { [weak self] in
                guard let targetMemberID = reply.authorID else { return }
                self?.presentReportAction(targetMemberID: targetMemberID)
            }
        )
        return cell
    }
}

private struct DynamicReply {
    let authorID: UUID?
    let authorName: String
    let avatarName: String
    let note: String
    let isOwn: Bool
}

@MainActor
private final class DynamicDetailHeaderCell: UICollectionViewCell {
    static let reuseIdentifier = "DynamicDetailHeaderCell"

    private let coverScrollView = UIScrollView()
    private let coverStackView = UIStackView()
    private let pageIndicatorStackView = UIStackView()
    private let avatarImageView = UIImageView(image: UIImage(named: "home_avatar"))
    private let authorLabel = UILabel()
    private let captionLabel = UILabel()
    private let reactionButton = UIButton(type: .custom)
    private let reactionCountLabel = UILabel()
    private let tagStackView = UIStackView()
    fileprivate let repliesTitleLabel = UILabel()
    private let leadingLineView = UIView()
    private let trailingLineView = UIView()
    private var onAvatarTapped: (() -> Void)?
    private var onReactionTapped: (() -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        coverStackView.arrangedSubviews.forEach {
            coverStackView.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }
        pageIndicatorStackView.arrangedSubviews.forEach {
            pageIndicatorStackView.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }
        coverScrollView.setContentOffset(.zero, animated: false)
        captionLabel.text = nil
        reactionCountLabel.text = nil
        onAvatarTapped = nil
        onReactionTapped = nil
    }

    func configure(
        imageNames: [String],
        caption: String,
        authorName: String,
        avatarName: String,
        theme: String,
        reactionCount: String,
        isReacted: Bool,
        onReactionTapped: @escaping () -> Void,
        onAvatarTapped: (() -> Void)?
    ) {
        let displayImageNames = imageNames.isEmpty ? ["home_reaction_castle"] : Array(imageNames.prefix(3))
        configureCovers(displayImageNames)
        configureIndicators(count: displayImageNames.count, currentIndex: 0)
        configureTags(theme: theme)
        avatarImageView.image = Self.avatarImage(for: avatarName)
        authorLabel.text = authorName.isEmpty ? "Apien" : authorName
        captionLabel.text = caption.isEmpty ? "Just had the best random conversation tonight. Sometimes..." : caption
        updateReaction(reactionCount: reactionCount, isReacted: isReacted)
        self.onReactionTapped = onReactionTapped
        self.onAvatarTapped = onAvatarTapped
        avatarImageView.isUserInteractionEnabled = onAvatarTapped != nil
    }

    func updateReaction(reactionCount: String, isReacted: Bool) {
        reactionCountLabel.text = reactionCount
        reactionButton.setImage(
            UIImage(named: isReacted ? "reaction" : "reaction_un")?.withRenderingMode(.alwaysOriginal),
            for: .normal
        )
    }

    private func setupView() {
        contentView.backgroundColor = .clear

        coverScrollView.isPagingEnabled = true
        coverScrollView.showsHorizontalScrollIndicator = false
        coverScrollView.showsVerticalScrollIndicator = false
        coverScrollView.bounces = true
        coverScrollView.delegate = self
        coverScrollView.clipsToBounds = true
        coverScrollView.layer.cornerRadius = 22
        coverScrollView.layer.maskedCorners = [.layerMinXMaxYCorner, .layerMaxXMaxYCorner]

        coverStackView.axis = .horizontal
        coverStackView.alignment = .fill
        coverStackView.distribution = .fillEqually
        coverStackView.spacing = 0

        pageIndicatorStackView.axis = .horizontal
        pageIndicatorStackView.alignment = .center
        pageIndicatorStackView.spacing = 9

        avatarImageView.contentMode = .scaleAspectFill
        avatarImageView.clipsToBounds = true
        avatarImageView.layer.cornerRadius = 18
        avatarImageView.layer.borderWidth = 1.4
        avatarImageView.layer.borderColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1).cgColor
        avatarImageView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(handleAvatarTapped)))

        authorLabel.textColor = .black
        authorLabel.font = .monospacedSystemFont(ofSize: 16, weight: .bold)
        authorLabel.adjustsFontSizeToFitWidth = true
        authorLabel.minimumScaleFactor = 0.72

        captionLabel.textColor = .black
        captionLabel.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        captionLabel.numberOfLines = 2
        captionLabel.lineBreakMode = .byTruncatingTail

        reactionButton.setImage(UIImage(named: "reaction_un")?.withRenderingMode(.alwaysOriginal), for: .normal)
        reactionButton.imageView?.contentMode = .scaleAspectFit
        reactionButton.contentHorizontalAlignment = .fill
        reactionButton.contentVerticalAlignment = .fill
        reactionButton.addTarget(self, action: #selector(handleReactionTapped), for: .touchUpInside)
        reactionCountLabel.textColor = .black
        reactionCountLabel.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        reactionCountLabel.textAlignment = .center

        tagStackView.axis = .horizontal
        tagStackView.alignment = .center
        tagStackView.distribution = .fill
        tagStackView.spacing = 7

        repliesTitleLabel.text = "Comments"
        repliesTitleLabel.textColor = .black
        repliesTitleLabel.font = .monospacedSystemFont(ofSize: 16, weight: .bold)

        leadingLineView.backgroundColor = .black.withAlphaComponent(0.85)
        trailingLineView.backgroundColor = .black.withAlphaComponent(0.85)

        contentView.addSubview(coverScrollView)
        coverScrollView.addSubview(coverStackView)
        contentView.addSubview(pageIndicatorStackView)
        contentView.addSubview(avatarImageView)
        contentView.addSubview(authorLabel)
        contentView.addSubview(captionLabel)
        contentView.addSubview(reactionButton)
        contentView.addSubview(reactionCountLabel)
        contentView.addSubview(tagStackView)
        contentView.addSubview(leadingLineView)
        contentView.addSubview(repliesTitleLabel)
        contentView.addSubview(trailingLineView)

        coverScrollView.snp.makeConstraints { make in
            make.leading.trailing.top.equalToSuperview()
            make.height.equalTo(contentView.snp.width).multipliedBy(1.0)
        }

        coverStackView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.height.equalTo(coverScrollView)
        }

        pageIndicatorStackView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.bottom.equalTo(coverScrollView).offset(-20)
        }

        avatarImageView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(20)
            make.top.equalTo(coverScrollView.snp.bottom).offset(24)
            make.width.height.equalTo(36)
        }

        authorLabel.snp.makeConstraints { make in
            make.leading.equalTo(avatarImageView)
            make.top.equalTo(avatarImageView.snp.bottom).offset(2)
            make.width.equalTo(80)
        }

        captionLabel.snp.makeConstraints { make in
            make.leading.equalTo(avatarImageView.snp.trailing).offset(36)
            make.top.equalTo(avatarImageView).offset(4)
            make.trailing.equalTo(reactionButton.snp.leading).offset(-16)
        }

        reactionButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-33)
            make.top.equalTo(captionLabel).offset(2)
            make.width.height.equalTo(36)
        }

        reactionCountLabel.snp.makeConstraints { make in
            make.centerX.equalTo(reactionButton)
            make.top.equalTo(reactionButton.snp.bottom).offset(8)
        }

        tagStackView.snp.makeConstraints { make in
            make.leading.equalTo(captionLabel)
            make.trailing.lessThanOrEqualToSuperview().offset(-16)
            make.top.equalTo(captionLabel.snp.bottom).offset(20)
            make.height.equalTo(32)
        }

        repliesTitleLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(58)
            make.top.equalTo(tagStackView.snp.bottom).offset(24)
        }

        leadingLineView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(20)
            make.trailing.equalTo(repliesTitleLabel.snp.leading).offset(-8)
            make.centerY.equalTo(repliesTitleLabel)
            make.height.equalTo(1)
        }

        trailingLineView.snp.makeConstraints { make in
            make.leading.equalTo(repliesTitleLabel.snp.trailing).offset(8)
            make.trailing.equalToSuperview().offset(-20)
            make.centerY.equalTo(repliesTitleLabel)
            make.height.equalTo(1)
        }

        trailingLineView.snp.makeConstraints { make in
            make.bottom.equalToSuperview()
        }
    }

    private static func makeTagLabel() -> UILabel {
        let label = UILabel()
        label.textColor = .black
        label.font = .monospacedSystemFont(ofSize: 12, weight: .regular)
        label.textAlignment = .center
        label.adjustsFontSizeToFitWidth = true
        label.minimumScaleFactor = 0.72
        label.backgroundColor = UIColor(
            red: 231.0 / 255.0,
            green: 244.0 / 255.0,
            blue: 128.0 / 255.0,
            alpha: 1
        )
        label.layer.cornerRadius = 16
        label.layer.masksToBounds = true
        label.snp.makeConstraints { make in
            make.height.equalTo(32)
        }
        return label
    }

    private func configureTags(theme: String) {
        tagStackView.arrangedSubviews.forEach {
            tagStackView.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }

        let trimmedTheme = theme.trimmingCharacters(in: .whitespacesAndNewlines)
        let title = "# \(trimmedTheme.isEmpty ? "Theme" : trimmedTheme)"
        (0..<3).forEach { _ in
            let label = Self.makeTagLabel()
            label.text = title
            tagStackView.addArrangedSubview(label)
            label.snp.makeConstraints { make in
                make.width.equalTo(76)
            }
        }
    }

    private func configureCovers(_ imageNames: [String]) {
        coverStackView.arrangedSubviews.forEach {
            coverStackView.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }

        imageNames.forEach { imageName in
            let imageView = UIImageView(image: Self.coverImage(for: imageName))
            imageView.contentMode = .scaleAspectFill
            imageView.clipsToBounds = true
            coverStackView.addArrangedSubview(imageView)
            imageView.snp.makeConstraints { make in
                make.width.equalTo(coverScrollView)
            }
        }

        coverStackView.snp.remakeConstraints { make in
            make.edges.equalToSuperview()
            make.height.equalTo(coverScrollView)
            make.width.equalTo(coverScrollView).multipliedBy(CGFloat(imageNames.count))
        }
    }

    private func configureIndicators(count: Int, currentIndex: Int) {
        pageIndicatorStackView.arrangedSubviews.forEach {
            pageIndicatorStackView.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }

        guard count > 1 else {
            pageIndicatorStackView.isHidden = true
            return
        }

        pageIndicatorStackView.isHidden = false
        (0..<count).forEach { index in
            let indicator = UIView()
            indicator.backgroundColor = .white.withAlphaComponent(index == currentIndex ? 1 : 0.55)
            indicator.layer.cornerRadius = 4
            pageIndicatorStackView.addArrangedSubview(indicator)
            indicator.snp.makeConstraints { make in
                make.width.equalTo(index == currentIndex ? 46 : 30)
                make.height.equalTo(8)
            }
        }
    }

    private static func coverImage(for imageName: String) -> UIImage? {
        if let image = LocalImageStore.image(from: imageName) {
            return image
        }
        if let videoURL = LocalVideoStore.localVideoURL(from: imageName),
           let thumbnail = VideoThumbnailGenerator.thumbnail(from: videoURL) {
            return thumbnail
        }
        return UIImage(named: imageName) ?? UIImage(named: "home_reaction_castle") ?? UIImage(named: "home_reaction_park")
    }

    @objc private func handleAvatarTapped() {
        onAvatarTapped?()
    }

    @objc private func handleReactionTapped() {
        onReactionTapped?()
    }

    private static func avatarImage(for avatarName: String) -> UIImage? {
        UIImage(named: avatarName)
            ?? LocalImageStore.image(from: avatarName)
            ?? UIImage(systemName: avatarName)
            ?? UIImage(named: "home_avatar")
    }
}

extension DynamicDetailHeaderCell: UIScrollViewDelegate {
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        updateIndicator(for: scrollView)
    }

    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        if !decelerate {
            updateIndicator(for: scrollView)
        }
    }

    private func updateIndicator(for scrollView: UIScrollView) {
        guard scrollView.bounds.width > 0 else { return }
        let count = pageIndicatorStackView.arrangedSubviews.count
        guard count > 1 else { return }
        let page = Int(round(scrollView.contentOffset.x / scrollView.bounds.width))
        let index = min(max(page, 0), count - 1)
        configureIndicators(count: count, currentIndex: index)
    }
}

@MainActor
private final class DynamicReplyCell: UICollectionViewCell {
    static let reuseIdentifier = "DynamicReplyCell"

    private let containerView = UIView()
    private let avatarImageView = UIImageView(image: UIImage(named: "home_avatar"))
    private let nameLabel = UILabel()
    private let noteLabel = UILabel()
    private let moreButton = UIButton(type: .custom)
    private var onAvatarTapped: (() -> Void)?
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
        onAvatarTapped = nil
        onMoreTapped = nil
    }

    func configure(
        with reply: DynamicReply,
        onAvatarTapped: @escaping () -> Void,
        onMoreTapped: @escaping () -> Void
    ) {
        avatarImageView.image = Self.avatarImage(for: reply.avatarName)
        avatarImageView.isUserInteractionEnabled = !reply.isOwn
        nameLabel.text = reply.authorName
        noteLabel.text = reply.note
        moreButton.isHidden = reply.isOwn
        self.onAvatarTapped = reply.isOwn ? nil : onAvatarTapped
        self.onMoreTapped = onMoreTapped
    }

    private func setupView() {
        contentView.backgroundColor = .clear

        containerView.backgroundColor = UIColor(
            red: 253.0 / 255.0,
            green: 254.0 / 255.0,
            blue: 240.0 / 255.0,
            alpha: 1
        )
        containerView.layer.cornerRadius = 20
        containerView.layer.borderWidth = 1
        containerView.layer.borderColor = UIColor(
            red: 231.0 / 255.0,
            green: 244.0 / 255.0,
            blue: 128.0 / 255.0,
            alpha: 1
        ).cgColor

        avatarImageView.contentMode = .scaleAspectFill
        avatarImageView.clipsToBounds = true
        avatarImageView.layer.cornerRadius = 16
        avatarImageView.layer.borderWidth = 1.2
        avatarImageView.layer.borderColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1).cgColor
        avatarImageView.isUserInteractionEnabled = true
        avatarImageView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(handleAvatarTapped)))

        nameLabel.textColor = .black
        nameLabel.font = .monospacedSystemFont(ofSize: 16, weight: .bold)

        noteLabel.textColor = .black
        noteLabel.font = .monospacedSystemFont(ofSize: 12, weight: .regular)

        moreButton.setImage(UIImage(named: "com_cell_more")?.withRenderingMode(.alwaysOriginal), for: .normal)
        moreButton.imageView?.contentMode = .scaleAspectFit
        moreButton.addTarget(self, action: #selector(handleMoreTapped), for: .touchUpInside)

        contentView.addSubview(containerView)
        containerView.addSubview(avatarImageView)
        containerView.addSubview(nameLabel)
        containerView.addSubview(noteLabel)
        containerView.addSubview(moreButton)

        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        avatarImageView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(16)
            make.top.equalToSuperview().offset(10)
            make.width.height.equalTo(32)
        }

        nameLabel.snp.makeConstraints { make in
            make.leading.equalTo(avatarImageView.snp.trailing).offset(10)
            make.centerY.equalTo(avatarImageView)
            make.trailing.lessThanOrEqualTo(moreButton.snp.leading).offset(-16)
        }

        moreButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-16)
            make.top.equalToSuperview().offset(10)
        }

        noteLabel.snp.makeConstraints { make in
            make.leading.equalTo(avatarImageView)
            make.top.equalTo(avatarImageView.snp.bottom).offset(2)
            make.trailing.equalToSuperview().offset(-16)
        }
    }

    @objc private func handleMoreTapped() {
        onMoreTapped?()
    }

    @objc private func handleAvatarTapped() {
        onAvatarTapped?()
    }

    private static func avatarImage(for avatarName: String) -> UIImage? {
        UIImage(named: avatarName)
            ?? LocalImageStore.image(from: avatarName)
            ?? UIImage(systemName: avatarName)
            ?? UIImage(named: "home_avatar")
    }
}
