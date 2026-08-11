import SnapKit
import UIKit

private struct VideoReplyItem: Hashable {
    let authorID: UUID
    let name: String
    let avatarImageName: String
    let note: String
    let isOwn: Bool
}

@MainActor
final class TrilyVideoCommentsViewController: UIViewController, UICollectionViewDataSource {
    private let entryID: UUID
    private let session: AppSession
    private let memberRepository: MemberRepository
    private let entryRepository: EntryRepository
    private let replyRepository: ReplyRepository
    private let onLogIn: () -> Void
    private let onRepliesChanged: () -> Void
    private let onProfileOpened: () -> Void
    private let dimmingView = UIView()
    private let closeButton = UIButton(type: .custom)
    private let panelView = VideoRepliesPanelView()
    private let titleLabel = UILabel()
    private let leftLineView = UIView()
    private let rightLineView = UIView()
    private let inputBarView = UIView()
    private let textField = UITextField()
    private let sendButton = UIButton(type: .custom)
    private lazy var collectionView = UICollectionView(
        frame: .zero,
        collectionViewLayout: Self.makeLayout()
    )
    private let emptyView = TEmptyView()

    private var replies: [VideoReplyItem] = []
    private var didAnimateIn = false
    private var keyboardAvoidanceManager: KeyboardAvoidanceManager?

    init(
        entryID: UUID,
        session: AppSession,
        memberRepository: MemberRepository,
        entryRepository: EntryRepository,
        replyRepository: ReplyRepository,
        onLogIn: @escaping () -> Void,
        onRepliesChanged: @escaping () -> Void,
        onProfileOpened: @escaping () -> Void
    ) {
        self.entryID = entryID
        self.session = session
        self.memberRepository = memberRepository
        self.entryRepository = entryRepository
        self.replyRepository = replyRepository
        self.onLogIn = onLogIn
        self.onRepliesChanged = onRepliesChanged
        self.onProfileOpened = onProfileOpened
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        loadReplies()
        setupView()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard !didAnimateIn else { return }
        didAnimateIn = true
        animateIn()
    }

    private func setupView() {
        view.backgroundColor = .clear

        dimmingView.backgroundColor = UIColor.black.withAlphaComponent(0.84)
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissSheet))
        dimmingView.addGestureRecognizer(tapGesture)

        closeButton.setImage(UIImage(systemName: "xmark"), for: .normal)
        closeButton.tintColor = .white
        closeButton.alpha = 0
        closeButton.addTarget(self, action: #selector(dismissSheet), for: .touchUpInside)

        titleLabel.text = "Comments"
        titleLabel.font = .systemFont(ofSize: 17, weight: .bold)
        titleLabel.textColor = .black

        [leftLineView, rightLineView].forEach {
            $0.backgroundColor = .black
        }

        collectionView.backgroundColor = .clear
        collectionView.showsVerticalScrollIndicator = false
        collectionView.keyboardDismissMode = .interactive
        collectionView.contentInsetAdjustmentBehavior = .never
        collectionView.dataSource = self
        collectionView.register(VideoReplyCell.self, forCellWithReuseIdentifier: VideoReplyCell.reuseIdentifier)

        inputBarView.backgroundColor = UIColor(red: 0.93, green: 0.67, blue: 0.98, alpha: 1)
        inputBarView.layer.cornerRadius = 27
        inputBarView.layer.shadowColor = UIColor.black.cgColor
        inputBarView.layer.shadowOpacity = 0.12
        inputBarView.layer.shadowOffset = CGSize(width: 0, height: 6)
        inputBarView.layer.shadowRadius = 10

        textField.attributedPlaceholder = NSAttributedString(
            string: "Say something",
            attributes: [
                .foregroundColor: UIColor.black.withAlphaComponent(0.45),
                .font: UIFont.monospacedSystemFont(ofSize: 14, weight: .regular)
            ]
        )
        textField.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        textField.textColor = .black
        textField.tintColor = .black
        textField.enableKeyboardDismissal(returnKeyType: .send)
        textField.addTarget(self, action: #selector(sendReply), for: .editingDidEndOnExit)

        sendButton.setImage(UIImage(systemName: "paperplane", withConfiguration: UIImage.SymbolConfiguration(pointSize: 27, weight: .regular)), for: .normal)
        sendButton.tintColor = .black
        sendButton.addTarget(self, action: #selector(sendReply), for: .touchUpInside)

        view.addSubview(dimmingView)
        view.addSubview(closeButton)
        view.addSubview(panelView)
        panelView.addSubview(titleLabel)
        panelView.addSubview(leftLineView)
        panelView.addSubview(rightLineView)
        panelView.addSubview(collectionView)
        panelView.addSubview(emptyView)
        panelView.addSubview(inputBarView)
        inputBarView.addSubview(textField)
        inputBarView.addSubview(sendButton)

        dimmingView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        panelView.snp.makeConstraints { make in
            make.leading.trailing.bottom.equalToSuperview()
            make.height.equalTo(504)
        }

        closeButton.snp.makeConstraints { make in
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-20)
            make.bottom.equalTo(panelView.snp.top).offset(-8)
            make.width.height.equalTo(28)
        }

        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(17)
            make.centerX.equalToSuperview()
        }

        leftLineView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(18)
            make.trailing.equalTo(titleLabel.snp.leading).offset(-8)
            make.centerY.equalTo(titleLabel)
            make.height.equalTo(1)
        }

        rightLineView.snp.makeConstraints { make in
            make.leading.equalTo(titleLabel.snp.trailing).offset(8)
            make.trailing.equalToSuperview().offset(-18)
            make.centerY.equalTo(titleLabel)
            make.height.equalTo(1)
        }

        collectionView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.top.equalTo(titleLabel.snp.bottom).offset(22)
            make.bottom.equalTo(inputBarView.snp.top).offset(-20)
        }

        emptyView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.top.bottom.equalTo(collectionView)
        }

        var bottomConstraint: Constraint?
        inputBarView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(20)
            make.trailing.equalToSuperview().offset(-20)
            bottomConstraint = make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-28).constraint
            make.height.equalTo(55)
        }

        if let bottomConstraint {
            keyboardAvoidanceManager = KeyboardAvoidanceManager(
                hostView: view,
                bottomConstraint: bottomConstraint,
                restingOffset: -28
            )
        }

        textField.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(16)
            make.trailing.equalTo(sendButton.snp.leading).offset(-12)
            make.centerY.equalToSuperview()
        }

        sendButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-16)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(32)
        }

        updateEmptyState()
    }

    private func updateEmptyState() {
        let isEmpty = replies.isEmpty
        emptyView.isHidden = !isEmpty
        collectionView.isHidden = isEmpty
    }

    private static func makeLayout() -> UICollectionViewLayout {
        let itemSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1),
            heightDimension: .absolute(80)
        )
        let item = NSCollectionLayoutItem(layoutSize: itemSize)
        let group = NSCollectionLayoutGroup.vertical(layoutSize: itemSize, subitems: [item])
        let section = NSCollectionLayoutSection(group: group)
        section.interGroupSpacing = 12
        section.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 20, bottom: 12, trailing: 20)
        return UICollectionViewCompositionalLayout(section: section)
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        replies.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: VideoReplyCell.reuseIdentifier,
            for: indexPath
        ) as? VideoReplyCell else {
            return UICollectionViewCell()
        }
        let reply = replies[indexPath.item]
        cell.configure(
            with: reply,
            onAvatarTapped: { [weak self] in
                self?.openOtherProfile(item: reply)
            },
            onMoreTapped: { [weak self] in
                self?.presentReportAction(targetMemberID: reply.authorID)
            }
        )
        return cell
    }

    private func presentReportAction(targetMemberID: UUID) {
        guard GuestAccessGuard.allow(
            session: session,
            presenting: self,
            onLogIn: onLogIn
        ) else { return }

        let controller = TrilyModerationActionsViewController(
            currentMemberID: session.currentMember?.id,
            targetMemberID: targetMemberID,
            memberRepository: memberRepository,
            onShielded: { [weak self] in
                self?.loadReplies()
                self?.collectionView.reloadData()
                self?.updateEmptyState()
                self?.onRepliesChanged()
            }
        )
        controller.modalPresentationStyle = .overFullScreen
        controller.modalTransitionStyle = .crossDissolve
        present(controller, animated: true)
    }

    private func loadReplies() {
        let blockedMemberIDs: Set<UUID>
        if let currentMemberID = session.currentMember?.id {
            blockedMemberIDs = (try? memberRepository.blockedMemberIDs(for: currentMemberID)) ?? []
        } else {
            blockedMemberIDs = []
        }
        let records = (try? replyRepository.fetchReplies(
            entryID: entryID,
            excludingAuthorIDs: blockedMemberIDs
        )) ?? []
        replies = records.map { record in
            let member = memberRecord(for: record.authorID)
            return VideoReplyItem(
                authorID: record.authorID,
                name: member.displayName,
                avatarImageName: member.avatarName,
                note: record.content,
                isOwn: record.authorID == session.currentMember?.id
            )
        }
    }

    private func memberRecord(for memberID: UUID) -> MemberRecord {
        guard let object = try? memberRepository.member(id: memberID) else {
            return MemberRecord(
                id: memberID,
                account: "",
                email: "",
                displayName: "Member",
                avatarName: "home_avatar",
                bio: "",
                birthday: "",
                location: "",
                gender: "",
                isGuest: false
            )
        }
        return memberRepository.record(from: object)
    }

    @objc private func sendReply() {
        guard GuestAccessGuard.allow(
            session: session,
            presenting: self,
            onLogIn: onLogIn
        ) else { return }

        let content = textField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !content.isEmpty else { return }
        guard let authorID = session.currentMember?.id else {
            showToast(title: "Comments", note: "Please log in first.")
            return
        }

        do {
            try replyRepository.createReply(entryID: entryID, authorID: authorID, content: content)
            textField.text = nil
            loadReplies()
            collectionView.reloadData()
            updateEmptyState()
            onRepliesChanged()
        } catch {
            showToast(title: "Comments", note: "Failed to send the reply. Please try again.")
        }
    }

    @objc private func dismissSheet() {
        animateOut()
    }

    private func openOtherProfile(item: VideoReplyItem) {
        guard !item.isOwn, item.authorID != session.currentMember?.id else { return }
        onProfileOpened()
        let presenter = presentingViewController
        dismiss(animated: false) {
            guard let presenter else { return }
            let controller = TrilyPublicProfileViewController(
                name: item.name,
                avatarImageName: item.avatarImageName,
                memberID: item.authorID,
                session: self.session,
                memberRepository: self.memberRepository,
                entryRepository: self.entryRepository,
                replyRepository: self.replyRepository
            )
            controller.hidesBottomBarWhenPushed = true
            if let navigationController = presenter as? UINavigationController {
                navigationController.pushViewController(controller, animated: true)
            } else {
                presenter.navigationController?.pushViewController(controller, animated: true)
            }
        }
    }

    private func animateIn() {
        dimmingView.alpha = 0
        panelView.transform = CGAffineTransform(translationX: 0, y: 504)

        UIView.animate(withDuration: 0.24, delay: 0, options: [.curveEaseOut]) {
            self.dimmingView.alpha = 1
            self.closeButton.alpha = 1
            self.panelView.transform = .identity
        }
    }

    private func animateOut() {
        UIView.animate(withDuration: 0.18, delay: 0, options: [.curveEaseIn]) {
            self.dimmingView.alpha = 0
            self.closeButton.alpha = 0
            self.panelView.transform = CGAffineTransform(translationX: 0, y: 504)
        } completion: { _ in
            self.dismiss(animated: false)
        }
    }
}

private final class VideoRepliesPanelView: UIView {
    private let gradientLayer = CAGradientLayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        layer.insertSublayer(gradientLayer, at: 0)
        layer.cornerRadius = 17
        layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        layer.masksToBounds = true
        gradientLayer.colors = [
            UIColor(red: 0.94, green: 0.71, blue: 1.00, alpha: 1).cgColor,
            UIColor(red: 0.93, green: 1.00, blue: 0.33, alpha: 1).cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 0.5, y: 0)
        gradientLayer.endPoint = CGPoint(x: 0.5, y: 1)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = bounds
    }
}

private final class VideoReplyCell: UICollectionViewCell {
    static let reuseIdentifier = "VideoReplyCell"

    private let cardView = UIView()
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
        with item: VideoReplyItem,
        onAvatarTapped: @escaping () -> Void,
        onMoreTapped: @escaping () -> Void
    ) {
        nameLabel.text = item.name
        noteLabel.text = item.note
        avatarImageView.image = UIImage(named: item.avatarImageName)
            ?? LocalImageStore.image(from: item.avatarImageName)
            ?? UIImage(named: "home_avatar")
        avatarImageView.isUserInteractionEnabled = !item.isOwn
        moreButton.isHidden = item.isOwn
        self.onAvatarTapped = item.isOwn ? nil : onAvatarTapped
        self.onMoreTapped = onMoreTapped
    }

    private func setupView() {
        contentView.backgroundColor = .clear

        cardView.backgroundColor = UIColor(red: 0.83, green: 0.72, blue: 0.79, alpha: 0.78)
        cardView.layer.cornerRadius = 17
        cardView.layer.shadowColor = UIColor.white.cgColor
        cardView.layer.shadowOpacity = 0.20
        cardView.layer.shadowOffset = CGSize(width: 0, height: 0)
        cardView.layer.shadowRadius = 8

        avatarImageView.contentMode = .scaleAspectFill
        avatarImageView.clipsToBounds = true
        avatarImageView.layer.cornerRadius = 16
        avatarImageView.layer.borderWidth = 1
        avatarImageView.layer.borderColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1).cgColor
        avatarImageView.isUserInteractionEnabled = true
        avatarImageView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(avatarTapped)))

        nameLabel.font = .monospacedSystemFont(ofSize: 16, weight: .bold)
        nameLabel.textColor = .black

        noteLabel.font = .monospacedSystemFont(ofSize: 12, weight: .regular)
        noteLabel.textColor = .black

        moreButton.setImage(UIImage(named: "black_more")?.withRenderingMode(.alwaysOriginal), for: .normal)
        moreButton.imageView?.contentMode = .scaleAspectFit
        moreButton.addTarget(self, action: #selector(handleMoreTapped), for: .touchUpInside)

        contentView.addSubview(cardView)
        cardView.addSubview(avatarImageView)
        cardView.addSubview(nameLabel)
        cardView.addSubview(noteLabel)
        cardView.addSubview(moreButton)

        cardView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        avatarImageView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(16)
            make.top.equalToSuperview().offset(13)
            make.width.height.equalTo(32)
        }

        nameLabel.snp.makeConstraints { make in
            make.leading.equalTo(avatarImageView.snp.trailing).offset(12)
            make.top.equalToSuperview().offset(20)
            make.trailing.lessThanOrEqualTo(moreButton.snp.leading).offset(-12)
        }

        noteLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(16)
            make.top.equalTo(avatarImageView.snp.bottom).offset(5)
            make.trailing.lessThanOrEqualToSuperview().offset(-16)
        }

        moreButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-16)
            make.top.equalToSuperview().offset(12)
            make.width.height.equalTo(28)
        }
    }

    @objc private func avatarTapped() {
        onAvatarTapped?()
    }

    @objc private func handleMoreTapped() {
        onMoreTapped?()
    }
}
