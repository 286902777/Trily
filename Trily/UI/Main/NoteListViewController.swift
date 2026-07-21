import SnapKit
import UIKit

private struct NoteCardItem {
    let threadID: UUID
    let memberID: UUID
    let name: String
    let avatarName: String
    let note: String
    let unreadCount: Int64
}

@MainActor
final class NoteListViewController: UIViewController, UICollectionViewDataSource {
    private let session: AppSession
    private let memberRepository: MemberRepository
    private let entryRepository: EntryRepository
    private let replyRepository: ReplyRepository
    private let noteRepository: NoteRepository
    private let onLogOut: () -> Void
    private let backgroundImageView = UIImageView(image: UIImage(named: "c_bg"))
    private let titleLabel = UILabel()
    private lazy var collectionView = UICollectionView(
        frame: .zero,
        collectionViewLayout: Self.makeLayout()
    )
    private let emptyView = TEmptyView()
    private var restrictionListObserver: NSObjectProtocol?
    private var items: [NoteCardItem] = []

    init(
        session: AppSession,
        memberRepository: MemberRepository,
        entryRepository: EntryRepository,
        replyRepository: ReplyRepository,
        noteRepository: NoteRepository,
        onLogOut: @escaping () -> Void
    ) {
        self.session = session
        self.memberRepository = memberRepository
        self.entryRepository = entryRepository
        self.replyRepository = replyRepository
        self.noteRepository = noteRepository
        self.onLogOut = onLogOut
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        loadItems()
        setupView()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadItems()
        collectionView.reloadData()
        updateEmptyState()
    }

    private func setupView() {
        view.backgroundColor = .black
        setupBackground()
        setupTitle()
        setupCollectionView()
        setupEmptyView()
        setupRestrictionListObserver()
        updateEmptyState()
    }

    deinit {
        if let restrictionListObserver {
            NotificationCenter.default.removeObserver(restrictionListObserver)
        }
    }

    private func setupBackground() {
        backgroundImageView.contentMode = .scaleAspectFill
        backgroundImageView.clipsToBounds = true

        view.addSubview(backgroundImageView)
        backgroundImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    private func setupTitle() {
        titleLabel.text = "Conversation"
        titleLabel.font = .monospacedSystemFont(ofSize: 18, weight: .bold)
        titleLabel.textColor = .white

        view.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.top.equalTo(view.safeAreaLayoutGuide).offset(24)
        }
    }

    private func setupCollectionView() {
        collectionView.backgroundColor = .clear
        collectionView.alwaysBounceVertical = true
        collectionView.showsVerticalScrollIndicator = false
        collectionView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 108, right: 0)
        collectionView.verticalScrollIndicatorInsets = UIEdgeInsets(top: 0, left: 0, bottom: 108, right: 0)
        collectionView.contentInsetAdjustmentBehavior = .never
        collectionView.dataSource = self
        collectionView.register(NoteCardCell.self, forCellWithReuseIdentifier: NoteCardCell.reuseIdentifier)

        view.addSubview(collectionView)
        collectionView.snp.makeConstraints { make in
            make.leading.trailing.bottom.equalToSuperview()
            make.top.equalTo(titleLabel.snp.bottom).offset(16)
        }
    }

    private func setupEmptyView() {
        view.addSubview(emptyView)
        emptyView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.top.bottom.equalTo(collectionView)
        }
    }

    private func loadItems() {
        guard let currentMemberID = session.currentMember?.id else {
            items = []
            notifyUnreadCountChanged()
            return
        }
        let threads = (try? noteRepository.fetchThreads(currentMemberID: currentMemberID)) ?? []
        let blockedMemberIDs = (try? memberRepository.blockedMemberIDs(for: currentMemberID)) ?? []
        items = threads.compactMap { thread in
            let otherMemberID = thread.participantAID == currentMemberID
                ? thread.participantBID
                : thread.participantAID
            guard otherMemberID != currentMemberID else { return nil }
            guard !blockedMemberIDs.contains(otherMemberID) else { return nil }
            guard let object = try? memberRepository.member(id: otherMemberID) else { return nil }
            let member = memberRepository.record(from: object)
            return NoteCardItem(
                threadID: thread.id,
                memberID: member.id,
                name: member.displayName,
                avatarName: member.avatarName,
                note: thread.lastNoteText,
                unreadCount: thread.unreadCount
            )
        }
        notifyUnreadCountChanged()
    }

    private func notifyUnreadCountChanged() {
        let unreadCount = items.reduce(Int64(0)) { $0 + $1.unreadCount }
        NotificationCenter.default.post(
            name: .trilyUnreadNoteCountChanged,
            object: nil,
            userInfo: ["unreadCount": unreadCount]
        )
    }

    private func updateEmptyState() {
        let isEmpty = items.isEmpty
        emptyView.isHidden = !isEmpty
        collectionView.isHidden = isEmpty
    }

    private func setupRestrictionListObserver() {
        restrictionListObserver = NotificationCenter.default.addObserver(
            forName: .trilyRestrictionListChanged,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.loadItems()
                self?.collectionView.reloadData()
                self?.updateEmptyState()
            }
        }
    }

    private static func makeLayout() -> UICollectionViewLayout {
        let itemSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1),
            heightDimension: .fractionalHeight(1)
        )
        let item = NSCollectionLayoutItem(layoutSize: itemSize)

        let groupSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1),
            heightDimension: .absolute(218)
        )
        let group = NSCollectionLayoutGroup.horizontal(layoutSize: groupSize, subitem: item, count: 2)
        group.interItemSpacing = .fixed(22)

        let section = NSCollectionLayoutSection(group: group)
        section.interGroupSpacing = 16
        section.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 20, bottom: 0, trailing: 20)
        return UICollectionViewCompositionalLayout(section: section)
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        items.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: NoteCardCell.reuseIdentifier,
            for: indexPath
        ) as? NoteCardCell else {
            return UICollectionViewCell()
        }
        cell.configure(with: items[indexPath.item])
        cell.onConversation = { [weak self, weak collectionView, weak cell] in
            guard let self, let collectionView, let cell,
                  let currentIndexPath = collectionView.indexPath(for: cell),
                  self.items.indices.contains(currentIndexPath.item) else { return }
            self.showNoteDetail(item: self.items[currentIndexPath.item])
        }
        cell.onAvatarTap = { [weak self, weak collectionView, weak cell] in
            guard let self, let collectionView, let cell else { return }
            guard let currentIndexPath = collectionView.indexPath(for: cell), self.items.indices.contains(currentIndexPath.item) else { return }
            self.showOtherProfile(item: self.items[currentIndexPath.item])
        }
        return cell
    }

    private func showNoteDetail(item: NoteCardItem) {
        guard let currentMemberID = session.currentMember?.id,
              (try? memberRepository.isBlocked(
                  currentMemberID: currentMemberID,
                  targetMemberID: item.memberID
              )) != true else {
            loadItems()
            collectionView.reloadData()
            updateEmptyState()
            return
        }
        if (try? noteRepository.markThreadRead(
               threadID: item.threadID,
               currentMemberID: currentMemberID
            )) != nil {
            loadItems()
            collectionView.reloadData()
        }

        let viewController = NoteDetailViewController(
            threadID: item.threadID,
            otherMemberID: item.memberID,
            session: session,
            memberRepository: memberRepository,
            entryRepository: entryRepository,
            replyRepository: replyRepository,
            noteRepository: noteRepository,
            onLogOut: onLogOut
        )
        viewController.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(viewController, animated: true)
    }

    private func showOtherProfile(item: NoteCardItem) {
        guard let currentMemberID = session.currentMember?.id,
              (try? memberRepository.isBlocked(
                  currentMemberID: currentMemberID,
                  targetMemberID: item.memberID
              )) != true else {
            loadItems()
            collectionView.reloadData()
            updateEmptyState()
            return
        }
        let viewController = OtherProfileViewController(
            name: item.name,
            avatarImageName: item.avatarName,
            memberID: item.memberID,
            session: session,
            memberRepository: memberRepository,
            entryRepository: entryRepository,
            replyRepository: replyRepository,
            onLogOut: onLogOut
        )
        viewController.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(viewController, animated: true)
    }
}

@MainActor
private final class NoteCardCell: UICollectionViewCell {
    static let reuseIdentifier = "NoteCardCell"

    var onConversation: (() -> Void)?
    var onAvatarTap: (() -> Void)?

    private let cardView = UIView()
    private let avatarImageView = UIImageView(image: UIImage(named: "home_avatar"))
    private let nameLabel = UILabel()
    private let bubbleView = UIView()
    private let noteLabel = UILabel()
    private let unreadBadgeLabel = UILabel()
    private let conversationButton = UIButton(type: .custom)
    private let conversationIconView = UIImageView(image: UIImage(named: "conversation_cell_c"))

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        onConversation = nil
        onAvatarTap = nil
        unreadBadgeLabel.isHidden = true
        unreadBadgeLabel.text = nil
        avatarImageView.image = nil
    }

    func configure(with item: NoteCardItem) {
        avatarImageView.image = UIImage(named: item.avatarName)
            ?? LocalImageStore.image(from: item.avatarName)
            ?? UIImage(named: "home_avatar")
        nameLabel.text = item.name
        noteLabel.text = item.note
        unreadBadgeLabel.text = item.unreadCount > 99 ? "99+" : "\(item.unreadCount)"
        unreadBadgeLabel.isHidden = item.unreadCount <= 0
    }

    private func setupView() {
        contentView.backgroundColor = .clear

        cardView.backgroundColor = UIColor(red: 0.10, green: 0.11, blue: 0.10, alpha: 0.94)
        cardView.layer.cornerRadius = 18
        cardView.layer.borderWidth = 1
        cardView.layer.borderColor = UIColor.white.withAlphaComponent(0.12).cgColor
        cardView.layer.shadowColor = UIColor.white.cgColor
        cardView.layer.shadowOpacity = 0.16
        cardView.layer.shadowOffset = CGSize(width: 0, height: 0)
        cardView.layer.shadowRadius = 8

        avatarImageView.contentMode = .scaleAspectFill
        avatarImageView.layer.cornerRadius = 23
        avatarImageView.layer.borderWidth = 1
        avatarImageView.layer.borderColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1).cgColor
        avatarImageView.clipsToBounds = true
        avatarImageView.isUserInteractionEnabled = true
        avatarImageView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(avatarTapped)))

        nameLabel.font = .monospacedSystemFont(ofSize: 15, weight: .regular)
        nameLabel.textColor = .white
        nameLabel.textAlignment = .center

        bubbleView.backgroundColor = .white
        bubbleView.layer.cornerRadius = 9
        bubbleView.layer.masksToBounds = true

        noteLabel.font = .monospacedSystemFont(ofSize: 10, weight: .regular)
        noteLabel.textColor = UIColor(red: 0.13, green: 0.13, blue: 0.13, alpha: 1)
        noteLabel.textAlignment = .left
        noteLabel.numberOfLines = 4

        unreadBadgeLabel.backgroundColor = .red
        unreadBadgeLabel.textColor = .white
        unreadBadgeLabel.font = .monospacedSystemFont(ofSize: 8, weight: .bold)
        unreadBadgeLabel.textAlignment = .center
        unreadBadgeLabel.layer.cornerRadius = 7
        unreadBadgeLabel.layer.masksToBounds = true
        unreadBadgeLabel.isHidden = true

        conversationButton.setTitle("  Chat", for: .normal)
        conversationButton.setTitleColor(UIColor(red: 0.20, green: 0.17, blue: 0.24, alpha: 1), for: .normal)
        conversationButton.titleLabel?.font = .monospacedSystemFont(ofSize: 12, weight: .bold)
        conversationButton.backgroundColor = UIColor(red: 0.92, green: 0.66, blue: 0.98, alpha: 1)
        conversationButton.layer.cornerRadius = 14
        conversationButton.addTarget(self, action: #selector(conversation), for: .touchUpInside)

        conversationIconView.tintColor = UIColor(red: 0.20, green: 0.17, blue: 0.24, alpha: 1)
        conversationIconView.contentMode = .scaleAspectFit

        contentView.addSubview(cardView)
        cardView.addSubview(avatarImageView)
        cardView.addSubview(nameLabel)
        cardView.addSubview(bubbleView)
        bubbleView.addSubview(noteLabel)
        cardView.addSubview(unreadBadgeLabel)
        cardView.addSubview(conversationButton)
        conversationButton.addSubview(conversationIconView)

        cardView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        avatarImageView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().offset(9)
            make.width.height.equalTo(46)
        }

        nameLabel.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(10)
            make.top.equalTo(avatarImageView.snp.bottom).offset(10)
        }

        bubbleView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(10)
            make.top.equalTo(nameLabel.snp.bottom).offset(10)
            make.height.equalTo(76)
        }

        noteLabel.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview().inset(8)
            make.bottom.lessThanOrEqualToSuperview().offset(-8)
        }

        unreadBadgeLabel.snp.makeConstraints { make in
            make.trailing.equalTo(bubbleView).offset(-4)
            make.top.equalTo(bubbleView).offset(-7)
            make.width.height.equalTo(14)
        }

        conversationButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(bubbleView.snp.bottom).offset(12)
            make.width.equalTo(86)
            make.height.equalTo(28)
            make.bottom.lessThanOrEqualToSuperview().offset(-10)
        }

        conversationIconView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(17)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(13)
        }
    }

    @objc private func conversation() {
        onConversation?()
    }

    @objc private func avatarTapped() {
        onAvatarTap?()
    }
}
