import SnapKit
import UIKit

private struct VideoCommentItem: Hashable {
    let authorID: UUID
    let name: String
    let avatarImageName: String
    let message: String
    let isOwn: Bool
}

@MainActor
final class VideoCommentsViewController: UIViewController, UICollectionViewDataSource {
    private let postID: UUID
    private let session: AppSession
    private let userRepository: UserRepository
    private let postRepository: PostRepository
    private let commentRepository: CommentRepository
    private let onCommentsChanged: () -> Void
    private let onProfileOpened: () -> Void
    private let dimmingView = UIView()
    private let closeButton = UIButton(type: .custom)
    private let panelView = VideoCommentsPanelView()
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

    private var comments: [VideoCommentItem] = []
    private var didAnimateIn = false

    init(
        postID: UUID,
        session: AppSession,
        userRepository: UserRepository,
        postRepository: PostRepository,
        commentRepository: CommentRepository,
        onCommentsChanged: @escaping () -> Void,
        onProfileOpened: @escaping () -> Void
    ) {
        self.postID = postID
        self.session = session
        self.userRepository = userRepository
        self.postRepository = postRepository
        self.commentRepository = commentRepository
        self.onCommentsChanged = onCommentsChanged
        self.onProfileOpened = onProfileOpened
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        loadComments()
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
        collectionView.contentInsetAdjustmentBehavior = .never
        collectionView.dataSource = self
        collectionView.register(VideoCommentCell.self, forCellWithReuseIdentifier: VideoCommentCell.reuseIdentifier)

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
        textField.addTarget(self, action: #selector(sendComment), for: .editingDidEndOnExit)

        sendButton.setImage(UIImage(systemName: "paperplane", withConfiguration: UIImage.SymbolConfiguration(pointSize: 27, weight: .regular)), for: .normal)
        sendButton.tintColor = .black
        sendButton.addTarget(self, action: #selector(sendComment), for: .touchUpInside)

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

        inputBarView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(20)
            make.trailing.equalToSuperview().offset(-20)
            make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-28)
            make.height.equalTo(55)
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
        let isEmpty = comments.isEmpty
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
        comments.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: VideoCommentCell.reuseIdentifier,
            for: indexPath
        ) as? VideoCommentCell else {
            return UICollectionViewCell()
        }
        let comment = comments[indexPath.item]
        cell.configure(
            with: comment,
            onAvatarTapped: { [weak self] in
                self?.openOtherProfile(item: comment)
            },
            onMoreTapped: { [weak self] in
                self?.presentReportAction(targetUserID: comment.authorID)
            }
        )
        return cell
    }

    private func presentReportAction(targetUserID: UUID) {
        let controller = ReportActionViewController(
            currentUserID: session.currentUser?.id,
            targetUserID: targetUserID,
            userRepository: userRepository,
            onShielded: { [weak self] in
                self?.loadComments()
                self?.collectionView.reloadData()
            }
        )
        controller.modalPresentationStyle = .overFullScreen
        controller.modalTransitionStyle = .crossDissolve
        present(controller, animated: true)
    }

    private func loadComments() {
        let records = (try? commentRepository.fetchComments(postID: postID)) ?? []
        comments = records.map { record in
            let user = userRecord(for: record.authorID)
            return VideoCommentItem(
                authorID: record.authorID,
                name: user.displayName,
                avatarImageName: user.avatarName,
                message: record.content,
                isOwn: record.authorID == session.currentUser?.id
            )
        }
    }

    private func userRecord(for userID: UUID) -> UserRecord {
        guard let object = try? userRepository.user(id: userID) else {
            return UserRecord(
                id: userID,
                account: "",
                email: "",
                displayName: "User",
                avatarName: "home_avatar",
                bio: "",
                birthday: "",
                location: "",
                gender: "",
                isGuest: false
            )
        }
        return userRepository.record(from: object)
    }

    @objc private func sendComment() {
        let content = textField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !content.isEmpty else { return }
        guard let authorID = session.currentUser?.id else {
            showToast(title: "Comments", message: "Please log in first.")
            return
        }

        do {
            try commentRepository.createComment(postID: postID, authorID: authorID, content: content)
            textField.text = nil
            loadComments()
            collectionView.reloadData()
            updateEmptyState()
            onCommentsChanged()
        } catch {
            showToast(title: "Comments", message: "Failed to send the comment. Please try again.")
        }
    }

    @objc private func dismissSheet() {
        animateOut()
    }

    private func openOtherProfile(item: VideoCommentItem) {
        guard !item.isOwn, item.authorID != session.currentUser?.id else { return }
        onProfileOpened()
        let presenter = presentingViewController
        dismiss(animated: false) {
            guard let presenter else { return }
            let controller = OtherProfileViewController(
                name: item.name,
                avatarImageName: item.avatarImageName,
                userID: item.authorID,
                session: self.session,
                userRepository: self.userRepository,
                postRepository: self.postRepository,
                commentRepository: self.commentRepository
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

private final class VideoCommentsPanelView: UIView {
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

private final class VideoCommentCell: UICollectionViewCell {
    static let reuseIdentifier = "VideoCommentCell"

    private let cardView = UIView()
    private let avatarImageView = UIImageView(image: UIImage(named: "home_avatar"))
    private let nameLabel = UILabel()
    private let messageLabel = UILabel()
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
        with item: VideoCommentItem,
        onAvatarTapped: @escaping () -> Void,
        onMoreTapped: @escaping () -> Void
    ) {
        nameLabel.text = item.name
        messageLabel.text = item.message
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

        messageLabel.font = .monospacedSystemFont(ofSize: 12, weight: .regular)
        messageLabel.textColor = .black

        moreButton.setImage(UIImage(named: "black_more")?.withRenderingMode(.alwaysOriginal), for: .normal)
        moreButton.imageView?.contentMode = .scaleAspectFit
        moreButton.addTarget(self, action: #selector(handleMoreTapped), for: .touchUpInside)

        contentView.addSubview(cardView)
        cardView.addSubview(avatarImageView)
        cardView.addSubview(nameLabel)
        cardView.addSubview(messageLabel)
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

        messageLabel.snp.makeConstraints { make in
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
