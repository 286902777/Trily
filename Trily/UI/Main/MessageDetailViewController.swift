import PhotosUI
import SnapKit
import UIKit

private enum ChatMessageKind {
    case text(String)
    case image(UIImage)
}

private struct ChatMessage {
    let id: UUID
    let isOutgoing: Bool
    let kind: ChatMessageKind
    let time: String
}

@MainActor
final class MessageDetailViewController: UIViewController, UICollectionViewDataSource {
    private let threadID: UUID?
    private let otherUserID: UUID?
    private let session: AppSession?
    private let userRepository: UserRepository?
    private let postRepository: PostRepository?
    private let commentRepository: CommentRepository?
    private let messageRepository: MessageRepository?
    private let onLogOut: () -> Void
    private let backgroundImageView = UIImageView(image: UIImage(named: "c_bg"))
    private let navigationBar = AppNavigationBar()
    private let avatarImageView = UIImageView(image: UIImage(named: "home_avatar"))
    private let nameLabel = UILabel()
    private let imageButton = UIButton(type: .custom)
    private let videoButton = UIButton(type: .custom)
    private let moreButton = UIButton(type: .custom)
    private let messagesPanelView = UIView()
    private let inputBarView = UIView()
    private let messageTextField = UITextField()
    private let sendButton = UIButton(type: .custom)
    private lazy var collectionView = UICollectionView(
        frame: .zero,
        collectionViewLayout: Self.makeLayout()
    )
    private let emptyView = TEmptyView()

    private var otherUser: UserRecord?
    private var messages: [ChatMessage] = []

    init(
        threadID: UUID? = nil,
        otherUserID: UUID? = nil,
        session: AppSession? = nil,
        userRepository: UserRepository? = nil,
        postRepository: PostRepository? = nil,
        commentRepository: CommentRepository? = nil,
        messageRepository: MessageRepository? = nil,
        onLogOut: @escaping () -> Void = {}
    ) {
        self.threadID = threadID
        self.otherUserID = otherUserID
        self.session = session
        self.userRepository = userRepository
        self.postRepository = postRepository
        self.commentRepository = commentRepository
        self.messageRepository = messageRepository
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
        loadUserAndMessages()
        setupView()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        scrollToBottom(animated: false)
    }

    private func setupView() {
        view.backgroundColor = .black
        setupBackground()
        setupHeader()
        setupInputBar()
        setupMessagesPanel()
    }

    private func setupBackground() {
        backgroundImageView.contentMode = .scaleAspectFill
        backgroundImageView.clipsToBounds = true

        view.addSubview(backgroundImageView)
        backgroundImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    private func setupHeader() {
        navigationBar.configure(
            title: "",
            showsBackButton: true,
            style: .darkTitle,
            onBack: { [weak self] in
                self?.navigationController?.popViewController(animated: true)
            }
        )

        avatarImageView.image = avatarImage(for: otherUser)
        avatarImageView.contentMode = .scaleAspectFill
        avatarImageView.layer.cornerRadius = 20
        avatarImageView.layer.borderWidth = 1.0
        avatarImageView.layer.borderColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1).cgColor
        avatarImageView.clipsToBounds = true
        avatarImageView.isUserInteractionEnabled = true
        avatarImageView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(openOtherProfile)))

        nameLabel.text = otherUser?.displayName ?? "Chat"
        nameLabel.font = .monospacedSystemFont(ofSize: 16, weight: .bold)
        nameLabel.textColor = .white
        nameLabel.adjustsFontSizeToFitWidth = true
        nameLabel.minimumScaleFactor = 0.72

        configureHeaderImageButton(imageButton, imageName: "photo_nav")
        configureHeaderImageButton(videoButton, imageName: "video_nav")
        configureHeaderImageButton(moreButton, imageName: "icon_more_nav")
        imageButton.addTarget(self, action: #selector(selectImage), for: .touchUpInside)
        videoButton.addTarget(self, action: #selector(openVideoCall), for: .touchUpInside)
        moreButton.addTarget(self, action: #selector(showMore), for: .touchUpInside)
        moreButton.backgroundColor = UIColor.white.withAlphaComponent(0.12)
        moreButton.layer.cornerRadius = 20

        view.addSubview(navigationBar)
        view.addSubview(avatarImageView)
        view.addSubview(nameLabel)
        view.addSubview(imageButton)
        view.addSubview(videoButton)
        view.addSubview(moreButton)

        navigationBar.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.top.equalTo(view.safeAreaLayoutGuide).offset(12)
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-20)
        }

        avatarImageView.snp.makeConstraints { make in
            make.leading.equalTo(navigationBar.snp.leading).offset(56)
            make.centerY.equalTo(navigationBar)
            make.width.height.equalTo(40)
        }

        nameLabel.snp.makeConstraints { make in
            make.leading.equalTo(avatarImageView.snp.trailing).offset(12)
            make.centerY.equalTo(navigationBar)
            make.trailing.lessThanOrEqualTo(imageButton.snp.leading).offset(-14)
        }

        imageButton.snp.makeConstraints { make in
            make.trailing.equalTo(videoButton.snp.leading).offset(-10)
            make.centerY.equalTo(navigationBar)
            make.width.height.equalTo(40)
        }

        videoButton.snp.makeConstraints { make in
            make.trailing.equalTo(moreButton.snp.leading).offset(-10)
            make.centerY.equalTo(navigationBar)
            make.width.height.equalTo(40)
        }

        moreButton.snp.makeConstraints { make in
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-20)
            make.centerY.equalTo(navigationBar)
            make.width.height.equalTo(40)
        }
    }

    private func configureHeaderImageButton(_ button: UIButton, imageName: String) {
        button.setImage(UIImage(named: imageName)?.withRenderingMode(.alwaysOriginal), for: .normal)
        button.imageView?.contentMode = .scaleAspectFit
        button.adjustsImageWhenHighlighted = false
    }

    private func setupMessagesPanel() {
        messagesPanelView.backgroundColor = UIColor(red: 0.10, green: 0.11, blue: 0.10, alpha: 0.94)
        messagesPanelView.layer.cornerRadius = 20
        messagesPanelView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        messagesPanelView.layer.borderWidth = 1
        messagesPanelView.layer.borderColor = UIColor.white.withAlphaComponent(0.10).cgColor
        messagesPanelView.layer.shadowColor = UIColor.white.cgColor
        messagesPanelView.layer.shadowOpacity = 0.14
        messagesPanelView.layer.shadowOffset = CGSize(width: 0, height: 0)
        messagesPanelView.layer.shadowRadius = 8

        collectionView.backgroundColor = .clear
        collectionView.alwaysBounceVertical = true
        collectionView.showsVerticalScrollIndicator = false
        collectionView.keyboardDismissMode = .interactive
        collectionView.contentInsetAdjustmentBehavior = .never
        collectionView.dataSource = self
        collectionView.register(ChatTextMessageCell.self, forCellWithReuseIdentifier: ChatTextMessageCell.reuseIdentifier)
        collectionView.register(ChatImageMessageCell.self, forCellWithReuseIdentifier: ChatImageMessageCell.reuseIdentifier)

        view.insertSubview(messagesPanelView, belowSubview: inputBarView)
        messagesPanelView.addSubview(collectionView)
        messagesPanelView.addSubview(emptyView)

        messagesPanelView.snp.makeConstraints { make in
            make.leading.bottom.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom).offset(16)
        }

        collectionView.snp.makeConstraints { make in
            make.trailing.leading.equalToSuperview()
            make.top.equalTo(20)
            make.bottom.equalTo(inputBarView.snp.top).offset(-20)
        }

        emptyView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.top.bottom.equalTo(collectionView)
        }

        updateEmptyState()
    }

    private func setupInputBar() {
        inputBarView.backgroundColor = UIColor(red: 0.92, green: 0.66, blue: 0.98, alpha: 1)
        inputBarView.layer.cornerRadius = 27
        inputBarView.layer.masksToBounds = true

        messageTextField.attributedPlaceholder = NSAttributedString(
            string: "Say something",
            attributes: [
                .foregroundColor: UIColor.black.withAlphaComponent(0.55),
                .font: UIFont.monospacedSystemFont(ofSize: 14, weight: .regular)
            ]
        )
        messageTextField.textColor = .black
        messageTextField.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        messageTextField.returnKeyType = .send
        messageTextField.delegate = self

        let sendImage = UIImage(named: "send")
        sendButton.setImage(sendImage, for: .normal)
        sendButton.tintColor = .black
        sendButton.addTarget(self, action: #selector(sendText), for: .touchUpInside)

        view.addSubview(inputBarView)
        inputBarView.addSubview(messageTextField)
        inputBarView.addSubview(sendButton)

        inputBarView.snp.makeConstraints { make in
            make.leading.trailing.equalTo(view.safeAreaLayoutGuide).inset(20)
            make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-26)
            make.height.equalTo(54)
        }

        messageTextField.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(20)
            make.trailing.equalTo(sendButton.snp.leading).offset(-12)
            make.centerY.equalToSuperview()
        }

        sendButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-22)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(30)
        }
    }

    private static func makeLayout() -> UICollectionViewLayout {
        let itemSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1),
            heightDimension: .estimated(120)
        )
        let item = NSCollectionLayoutItem(layoutSize: itemSize)
        let group = NSCollectionLayoutGroup.vertical(layoutSize: itemSize, subitems: [item])
        let section = NSCollectionLayoutSection(group: group)
        section.interGroupSpacing = 16
        section.contentInsets = NSDirectionalEdgeInsets(top: 30, leading: 0, bottom: 24, trailing: 0)
        return UICollectionViewCompositionalLayout(section: section)
    }

    @objc private func sendText() {
        let text = messageTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !text.isEmpty else { return }
        if let currentUserID = session?.currentUser?.id,
           let targetUserID = otherUser?.id ?? otherUserID,
           (try? userRepository?.isBlocked(
               currentUserID: currentUserID,
               targetUserID: targetUserID
           )) == true {
            showToast(title: "Chat", message: "This user is in your blacklist.")
            return
        }
        messageTextField.text = nil

        if let threadID,
           let senderID = session?.currentUser?.id,
           let receiverID = otherUser?.id,
           let record = try? messageRepository?.sendMessage(
               threadID: threadID,
               senderID: senderID,
               receiverID: receiverID,
               text: text
           ) {
            appendMessage(chatMessage(from: record, currentUserID: senderID))
        } else {
            appendMessage(ChatMessage(
                id: UUID(),
                isOutgoing: true,
                kind: .text(text),
                time: Self.timeFormatter.string(from: Date())
            ))
        }
    }

    @objc private func selectImage() {
        var configuration = PHPickerConfiguration(photoLibrary: .shared())
        configuration.filter = .images
        configuration.selectionLimit = 1

        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = self
        present(picker, animated: true)
    }

    @objc private func openOtherProfile() {
        guard let otherUser else { return }
        let controller = OtherProfileViewController(
            name: otherUser.displayName,
            avatarImageName: otherUser.avatarName,
            userID: otherUser.id,
            session: session,
            userRepository: userRepository,
            postRepository: postRepository,
            commentRepository: commentRepository,
            onLogOut: onLogOut
        )
        controller.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(controller, animated: true)
    }

    @objc private func openVideoCall() {
        let controller = VideoCallViewController(contactName: nameLabel.text ?? "Apien")
        controller.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(controller, animated: true)
    }

    @objc private func showMore() {
        let controller = ReportActionViewController(
            currentUserID: session?.currentUser?.id,
            targetUserID: otherUser?.id ?? otherUserID,
            userRepository: userRepository,
            onShielded: { [weak self] in
                self?.navigationController?.popViewController(animated: true)
            }
        )
        controller.modalPresentationStyle = .overFullScreen
        controller.modalTransitionStyle = .crossDissolve
        present(controller, animated: true)
    }

    private func appendMessage(_ message: ChatMessage) {
        let indexPath = IndexPath(item: messages.count, section: 0)
        messages.append(message)
        updateEmptyState()
        collectionView.performBatchUpdates {
            collectionView.insertItems(at: [indexPath])
        } completion: { [weak self] _ in
            self?.scrollToBottom(animated: true)
        }
    }

    private func loadUserAndMessages() {
        if let otherUserID,
           let userRepository,
           let object = try? userRepository.user(id: otherUserID) {
            otherUser = userRepository.record(from: object)
        }

        guard let threadID, let currentUserID = session?.currentUser?.id else {
            messages = []
            return
        }
        if let messageRepository,
           (try? messageRepository.markThreadRead(
               threadID: threadID,
               currentUserID: currentUserID
           )) != nil {
            NotificationCenter.default.post(name: .trilyUnreadMessageCountChanged, object: nil)
        }
        let records = (try? messageRepository?.fetchMessages(threadID: threadID)) ?? []
        messages = records.map { chatMessage(from: $0, currentUserID: currentUserID) }
    }

    private func chatMessage(from record: MessageRecord, currentUserID: UUID) -> ChatMessage {
        ChatMessage(
            id: record.id,
            isOutgoing: record.senderID == currentUserID,
            kind: .text(record.text),
            time: Self.timeFormatter.string(from: record.createdAt)
        )
    }

    private func avatarImage(for user: UserRecord?) -> UIImage? {
        guard let avatarName = user?.avatarName, !avatarName.isEmpty else {
            return UIImage(named: "home_avatar")
        }
        return UIImage(named: avatarName)
            ?? LocalImageStore.image(from: avatarName)
            ?? UIImage(named: "home_avatar")
    }

    private static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter
    }()

    private func scrollToBottom(animated: Bool) {
        guard !messages.isEmpty else { return }
        collectionView.scrollToItem(
            at: IndexPath(item: messages.count - 1, section: 0),
            at: .bottom,
            animated: animated
        )
    }

    private func updateEmptyState() {
        let isEmpty = messages.isEmpty
        emptyView.isHidden = !isEmpty
        collectionView.isHidden = isEmpty
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        messages.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let message = messages[indexPath.item]
        switch message.kind {
        case .text(let text):
            guard let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: ChatTextMessageCell.reuseIdentifier,
                for: indexPath
            ) as? ChatTextMessageCell else {
                return UICollectionViewCell()
            }
            let user = message.isOutgoing ? session?.currentUser : otherUser
            cell.configure(
                text: text,
                time: message.time,
                isOutgoing: message.isOutgoing,
                avatarImage: avatarImage(for: user)
            )
            return cell

        case .image(let image):
            guard let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: ChatImageMessageCell.reuseIdentifier,
                for: indexPath
            ) as? ChatImageMessageCell else {
                return UICollectionViewCell()
            }
            let user = message.isOutgoing ? session?.currentUser : otherUser
            cell.configure(
                image: image,
                time: message.time,
                isOutgoing: message.isOutgoing,
                avatarImage: avatarImage(for: user)
            )
            return cell
        }
    }
}

extension MessageDetailViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        sendText()
        textField.resignFirstResponder()
        return true
    }
}

extension MessageDetailViewController: PHPickerViewControllerDelegate {
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)

        guard let itemProvider = results.first?.itemProvider,
              itemProvider.canLoadObject(ofClass: UIImage.self) else {
            return
        }

        itemProvider.loadObject(ofClass: UIImage.self) { [weak self] object, _ in
            guard let image = object as? UIImage else { return }
            Task { @MainActor in
                self?.appendMessage(ChatMessage(
                    id: UUID(),
                    isOutgoing: true,
                    kind: .image(image),
                    time: Self.timeFormatter.string(from: Date())
                ))
            }
        }
    }
}

@MainActor
private final class ChatTextMessageCell: UICollectionViewCell {
    static let reuseIdentifier = "ChatTextMessageCell"

    private let avatarImageView = UIImageView()
    private let bubbleView = UIView()
    private let messageLabel = UILabel()
    private let timeLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(text: String, time: String, isOutgoing: Bool, avatarImage: UIImage?) {
        avatarImageView.image = avatarImage
        messageLabel.text = text
        timeLabel.text = time
        bubbleView.backgroundColor = isOutgoing
            ? UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1)
            : UIColor(red: 0.92, green: 0.66, blue: 0.98, alpha: 1)

        avatarImageView.snp.remakeConstraints { make in
            make.top.equalToSuperview().offset(30)
            make.width.height.equalTo(44)
            if isOutgoing {
                make.trailing.equalToSuperview().offset(-20)
            } else {
                make.leading.equalToSuperview().offset(20)
            }
        }

        bubbleView.snp.remakeConstraints { make in
            make.top.equalToSuperview().offset(30)
            make.width.lessThanOrEqualToSuperview().multipliedBy(0.74)
            if isOutgoing {
                make.trailing.equalTo(avatarImageView.snp.leading).offset(-10)
                make.leading.greaterThanOrEqualToSuperview().offset(58)
            } else {
                make.leading.equalTo(avatarImageView.snp.trailing).offset(10)
                make.trailing.lessThanOrEqualToSuperview().offset(-58)
            }
        }

        timeLabel.snp.remakeConstraints { make in
            make.top.equalTo(bubbleView.snp.bottom).offset(14)
            make.bottom.equalToSuperview()
            if isOutgoing {
                make.leading.equalToSuperview().offset(58)
            } else {
                make.trailing.equalTo(bubbleView)
            }
        }
    }

    private func setupView() {
        contentView.backgroundColor = .clear

        avatarImageView.contentMode = .scaleAspectFill
        avatarImageView.layer.cornerRadius = 22
        avatarImageView.layer.borderWidth = 1.5
        avatarImageView.layer.borderColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1).cgColor
        avatarImageView.clipsToBounds = true

        bubbleView.layer.cornerRadius = 11
        bubbleView.layer.masksToBounds = true

        messageLabel.font = .monospacedSystemFont(ofSize: 16, weight: .regular)
        messageLabel.textColor = .black
        messageLabel.numberOfLines = 0

        timeLabel.font = .monospacedSystemFont(ofSize: 16, weight: .regular)
        timeLabel.textColor = .white.withAlphaComponent(0.48)

        contentView.addSubview(avatarImageView)
        contentView.addSubview(bubbleView)
        bubbleView.addSubview(messageLabel)
        contentView.addSubview(timeLabel)

        messageLabel.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(UIEdgeInsets(top: 20, left: 24, bottom: 20, right: 24))
        }
    }
}

@MainActor
private final class ChatImageMessageCell: UICollectionViewCell {
    static let reuseIdentifier = "ChatImageMessageCell"

    private let avatarImageView = UIImageView()
    private let bubbleView = UIView()
    private let messageImageView = UIImageView()
    private let timeLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(image: UIImage, time: String, isOutgoing: Bool, avatarImage: UIImage?) {
        avatarImageView.image = avatarImage
        messageImageView.image = image
        timeLabel.text = time

        avatarImageView.snp.remakeConstraints { make in
            make.top.equalToSuperview().offset(10)
            make.width.height.equalTo(44)
            if isOutgoing {
                make.trailing.equalToSuperview().offset(-20)
            } else {
                make.leading.equalToSuperview().offset(20)
            }
        }

        bubbleView.snp.remakeConstraints { make in
            make.top.equalToSuperview().offset(10)
            make.width.equalTo(236)
            make.height.equalTo(254)
            if isOutgoing {
                make.trailing.equalTo(avatarImageView.snp.leading).offset(-10)
            } else {
                make.leading.equalTo(avatarImageView.snp.trailing).offset(10)
            }
            make.leading.greaterThanOrEqualToSuperview().offset(20)
            make.trailing.lessThanOrEqualToSuperview().offset(-20)
        }

        timeLabel.snp.remakeConstraints { make in
            make.top.equalTo(bubbleView.snp.bottom).offset(16)
            make.leading.equalTo(bubbleView)
            make.bottom.equalToSuperview()
        }
    }

    private func setupView() {
        contentView.backgroundColor = .clear

        avatarImageView.contentMode = .scaleAspectFill
        avatarImageView.layer.cornerRadius = 22
        avatarImageView.layer.borderWidth = 1.5
        avatarImageView.layer.borderColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1).cgColor
        avatarImageView.clipsToBounds = true

        bubbleView.layer.cornerRadius = 20
        bubbleView.layer.borderWidth = 7
        bubbleView.layer.borderColor = UIColor.white.cgColor
        bubbleView.clipsToBounds = true

        messageImageView.contentMode = .scaleAspectFill
        messageImageView.clipsToBounds = true

        timeLabel.font = .monospacedSystemFont(ofSize: 16, weight: .regular)
        timeLabel.textColor = .white.withAlphaComponent(0.48)

        contentView.addSubview(avatarImageView)
        contentView.addSubview(bubbleView)
        bubbleView.addSubview(messageImageView)
        contentView.addSubview(timeLabel)

        messageImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
}
