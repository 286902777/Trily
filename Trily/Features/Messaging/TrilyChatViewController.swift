import PhotosUI
import SnapKit
import UIKit

private enum ConversationNoteKind {
    case text(String)
    case image(UIImage)
}

private struct ConversationNote {
    let id: UUID
    let isOutgoing: Bool
    let kind: ConversationNoteKind
    let time: String
}

@MainActor
final class TrilyChatViewController: UIViewController, UICollectionViewDataSource {
    private let threadID: UUID?
    private let otherMemberID: UUID?
    private let session: AppSession?
    private let memberRepository: MemberRepository?
    private let entryRepository: EntryRepository?
    private let replyRepository: ReplyRepository?
    private let noteRepository: NoteRepository?
    private let onLogOut: () -> Void
    private let backgroundImageView = UIImageView(image: UIImage(named: "trily_page_background"))
    private let navigationBar = AppNavigationBar()
    private let avatarImageView = UIImageView(image: UIImage(named: "home_avatar"))
    private let nameLabel = UILabel()
    private let imageButton = UIButton(type: .custom)
    private let videoButton = UIButton(type: .custom)
    private let moreButton = UIButton(type: .custom)
    private let notesPanelView = UIView()
    private let notesPanelImageView = UIImageView(image: UIImage(named: "trily_conversation_panel"))
    private let inputBarView = UIView()
    private let noteTextField = UITextField()
    private let sendButton = UIButton(type: .custom)
    private lazy var collectionView = UICollectionView(
        frame: .zero,
        collectionViewLayout: Self.makeLayout()
    )
    private let emptyView = TEmptyView()

    private var otherMember: MemberRecord?
    private var notes: [ConversationNote] = []
    private var keyboardAvoidanceManager: KeyboardAvoidanceManager?

    init(
        threadID: UUID? = nil,
        otherMemberID: UUID? = nil,
        session: AppSession? = nil,
        memberRepository: MemberRepository? = nil,
        entryRepository: EntryRepository? = nil,
        replyRepository: ReplyRepository? = nil,
        noteRepository: NoteRepository? = nil,
        onLogOut: @escaping () -> Void = {}
    ) {
        self.threadID = threadID
        self.otherMemberID = otherMemberID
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

    override var preferredStatusBarStyle: UIStatusBarStyle {
        .darkContent
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        loadMemberAndNotes()
        setupView()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        scrollToBottom(animated: false)
    }

    private func setupView() {
        view.backgroundColor = .white
        setupBackground()
        setupHeader()
        setupInputBar()
        setupNotesPanel()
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
            style: .lightTitle,
            onBack: { [weak self] in
                self?.navigationController?.popViewController(animated: true)
            }
        )

        avatarImageView.image = avatarImage(for: otherMember)
        avatarImageView.contentMode = .scaleAspectFill
        avatarImageView.layer.cornerRadius = 20
        avatarImageView.layer.borderWidth = 1.0
        avatarImageView.layer.borderColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1).cgColor
        avatarImageView.clipsToBounds = true
        avatarImageView.isUserInteractionEnabled = true
        avatarImageView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(openOtherProfile)))

        nameLabel.text = otherMember?.displayName ?? "Conversation"
        nameLabel.font = .monospacedSystemFont(ofSize: 16, weight: .bold)
        nameLabel.textColor = .black
        nameLabel.adjustsFontSizeToFitWidth = true
        nameLabel.minimumScaleFactor = 0.72

        configureHeaderImageButton(imageButton, imageName: "trily_conversation_photo")
        configureHeaderImageButton(videoButton, imageName: "trily_conversation_video")
        moreButton.setImage(UIImage(named: "artboard_04"), for: .normal)
        moreButton.tintColor = .black
        imageButton.addTarget(self, action: #selector(selectImage), for: .touchUpInside)
        videoButton.addTarget(self, action: #selector(openVideoCall), for: .touchUpInside)
        moreButton.addTarget(self, action: #selector(showMore), for: .touchUpInside)
        moreButton.backgroundColor = UIColor(white: 0.93, alpha: 1)
        moreButton.layer.cornerRadius = 20

        view.addSubview(navigationBar)
        view.addSubview(avatarImageView)
        view.addSubview(nameLabel)
        view.addSubview(imageButton)
//        view.addSubview(videoButton)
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
            make.trailing.equalTo(moreButton.snp.leading).offset(-10)
            make.centerY.equalTo(navigationBar)
            make.width.height.equalTo(40)
        }

//        videoButton.snp.makeConstraints { make in
//            make.trailing.equalTo(moreButton.snp.leading).offset(-10)
//            make.centerY.equalTo(navigationBar)
//            make.width.height.equalTo(40)
//        }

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

    private func setupNotesPanel() {
        notesPanelView.backgroundColor = .clear
        notesPanelImageView.contentMode = .scaleToFill

        collectionView.backgroundColor = .clear
        collectionView.alwaysBounceVertical = true
        collectionView.showsVerticalScrollIndicator = false
        collectionView.keyboardDismissMode = .interactive
        collectionView.contentInsetAdjustmentBehavior = .never
        collectionView.dataSource = self
        collectionView.register(ConversationTextNoteCell.self, forCellWithReuseIdentifier: ConversationTextNoteCell.reuseIdentifier)
        collectionView.register(ConversationImageNoteCell.self, forCellWithReuseIdentifier: ConversationImageNoteCell.reuseIdentifier)

        view.insertSubview(notesPanelView, belowSubview: inputBarView)
        notesPanelView.addSubview(notesPanelImageView)
        notesPanelView.addSubview(collectionView)
        notesPanelView.addSubview(emptyView)

        notesPanelView.snp.makeConstraints { make in
            make.leading.bottom.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom).offset(16)
        }

        notesPanelImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        collectionView.snp.makeConstraints { make in
            make.trailing.leading.equalToSuperview()
            make.top.equalToSuperview()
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

        noteTextField.attributedPlaceholder = NSAttributedString(
            string: "Say something",
            attributes: [
                .foregroundColor: UIColor.black.withAlphaComponent(0.55),
                .font: UIFont.monospacedSystemFont(ofSize: 14, weight: .regular)
            ]
        )
        noteTextField.textColor = .black
        noteTextField.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        noteTextField.returnKeyType = .send
        noteTextField.delegate = self

        let sendImage = UIImage(named: "send")
        sendButton.setImage(sendImage, for: .normal)
        sendButton.tintColor = .black
        sendButton.addTarget(self, action: #selector(sendText), for: .touchUpInside)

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
        section.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 0, bottom: 24, trailing: 0)
        return UICollectionViewCompositionalLayout(section: section)
    }

    @objc private func sendText() {
        let text = noteTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !text.isEmpty else { return }
        guard canExchangeNotes() else { return }
        noteTextField.text = nil

        if let threadID,
           let senderID = session?.currentMember?.id,
           let receiverID = otherMember?.id,
           let record = try? noteRepository?.sendNote(
               threadID: threadID,
               senderID: senderID,
               receiverID: receiverID,
               text: text
           ) {
            appendNote(conversationNote(from: record, currentMemberID: senderID))
        } else {
            appendNote(ConversationNote(
                id: UUID(),
                isOutgoing: true,
                kind: .text(text),
                time: Self.timeFormatter.string(from: Date())
            ))
        }
    }

    @objc private func selectImage() {
        guard canExchangeNotes() else { return }

        var configuration = PHPickerConfiguration(photoLibrary: .shared())
        configuration.filter = .images
        configuration.selectionLimit = 1

        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = self
        present(picker, animated: true)
    }

    @objc private func openOtherProfile() {
        guard let otherMember else { return }
        let controller = TrilyPublicProfileViewController(
            name: otherMember.displayName,
            avatarImageName: otherMember.avatarName,
            memberID: otherMember.id,
            session: session,
            memberRepository: memberRepository,
            entryRepository: entryRepository,
            replyRepository: replyRepository,
            onLogOut: onLogOut
        )
        controller.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(controller, animated: true)
    }

    @objc private func openVideoCall() {
        guard canExchangeNotes() else { return }

        let controller = TrilyVideoCallViewController(
            contactName: nameLabel.text ?? "Apien",
            session: session,
            onLogIn: onLogOut
        )
        controller.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(controller, animated: true)
    }

    @objc private func showMore() {
        guard GuestAccessGuard.allow(
            session: session,
            presenting: self,
            onLogIn: onLogOut
        ) else { return }

        let controller = TrilyModerationActionsViewController(
            currentMemberID: session?.currentMember?.id,
            targetMemberID: otherMember?.id ?? otherMemberID,
            memberRepository: memberRepository,
            onShielded: { [weak self] in
                self?.navigationController?.popViewController(animated: true)
            }
        )
        controller.modalPresentationStyle = .overFullScreen
        controller.modalTransitionStyle = .crossDissolve
        present(controller, animated: true)
    }

    private func appendNote(_ note: ConversationNote) {
        let indexPath = IndexPath(item: notes.count, section: 0)
        notes.append(note)
        updateEmptyState()
        collectionView.performBatchUpdates {
            collectionView.insertItems(at: [indexPath])
        } completion: { [weak self] _ in
            self?.scrollToBottom(animated: true)
        }
    }

    private func loadMemberAndNotes() {
        if let otherMemberID,
           let memberRepository,
           let object = try? memberRepository.member(id: otherMemberID) {
            otherMember = memberRepository.record(from: object)
        }

        guard let threadID, let currentMemberID = session?.currentMember?.id else {
            notes = []
            return
        }
        let records = (try? noteRepository?.fetchNotes(threadID: threadID)) ?? []
        notes = records.map { conversationNote(from: $0, currentMemberID: currentMemberID) }
    }

    private func conversationNote(from record: NoteRecord, currentMemberID: UUID) -> ConversationNote {
        let kind: ConversationNoteKind
        if !record.imageName.isEmpty, let image = LocalImageStore.image(from: record.imageName) {
            kind = .image(image)
        } else {
            kind = .text(record.text)
        }
        return ConversationNote(
            id: record.id,
            isOutgoing: record.senderID == currentMemberID,
            kind: kind,
            time: Self.timeFormatter.string(from: record.createdAt)
        )
    }

    private func sendImage(_ image: UIImage) {
        guard let senderID = session?.currentMember?.id,
              let receiverID = otherMember?.id ?? otherMemberID else { return }
        guard canExchangeNotes() else { return }

        guard let threadID, let noteRepository else {
            appendNote(ConversationNote(
                id: UUID(),
                isOutgoing: true,
                kind: .image(image),
                time: Self.timeFormatter.string(from: Date())
            ))
            return
        }

        do {
            let fileName = try LocalImageStore.saveSelectedImage(image)
            let imageName = LocalImageStore.entryIdentifier(for: [fileName])
            let record = try noteRepository.sendImage(
                threadID: threadID,
                senderID: senderID,
                receiverID: receiverID,
                imageName: imageName
            )
            appendNote(conversationNote(from: record, currentMemberID: senderID))
        } catch {
            showToast(title: "Conversation", note: "Failed to send the image. Please try again.")
        }
    }

    private func canExchangeNotes() -> Bool {
        guard let currentMemberID = session?.currentMember?.id,
              let targetMemberID = otherMember?.id ?? otherMemberID,
              let memberRepository else {
            showToast(title: "Conversation", note: "Unable to verify this connection.")
            return false
        }

        do {
            if try memberRepository.isBlocked(
                currentMemberID: currentMemberID,
                targetMemberID: targetMemberID
            ) {
                showToast(title: "Conversation", note: "This member is in your blacklist.")
                return false
            }
            guard try memberRepository.hasReciprocalConnection(
                between: currentMemberID,
                and: targetMemberID
            ) else {
                showToast(title: "Conversation", note: "Follow each other before continuing the conversation.")
                return false
            }
            return true
        } catch {
            showToast(title: "Conversation", note: "Unable to verify this connection.")
            return false
        }
    }

    private func avatarImage(for member: MemberRecord?) -> UIImage? {
        guard let avatarName = member?.avatarName, !avatarName.isEmpty else {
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
        guard !notes.isEmpty else { return }
        collectionView.scrollToItem(
            at: IndexPath(item: notes.count - 1, section: 0),
            at: .bottom,
            animated: animated
        )
    }

    private func updateEmptyState() {
        let isEmpty = notes.isEmpty
        emptyView.isHidden = !isEmpty
        collectionView.isHidden = isEmpty
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        notes.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let note = notes[indexPath.item]
        switch note.kind {
        case .text(let text):
            guard let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: ConversationTextNoteCell.reuseIdentifier,
                for: indexPath
            ) as? ConversationTextNoteCell else {
                return UICollectionViewCell()
            }
            let member = note.isOutgoing ? session?.currentMember : otherMember
            cell.configure(
                text: text,
                time: note.time,
                isOutgoing: note.isOutgoing,
                avatarImage: avatarImage(for: member)
            )
            return cell

        case .image(let image):
            guard let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: ConversationImageNoteCell.reuseIdentifier,
                for: indexPath
            ) as? ConversationImageNoteCell else {
                return UICollectionViewCell()
            }
            let member = note.isOutgoing ? session?.currentMember : otherMember
            cell.configure(
                image: image,
                time: note.time,
                isOutgoing: note.isOutgoing,
                avatarImage: avatarImage(for: member)
            )
            return cell
        }
    }
}

extension TrilyChatViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        sendText()
        textField.resignFirstResponder()
        return true
    }
}

extension TrilyChatViewController: PHPickerViewControllerDelegate {
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)

        guard let itemProvider = results.first?.itemProvider,
              itemProvider.canLoadObject(ofClass: UIImage.self) else {
            return
        }

        itemProvider.loadObject(ofClass: UIImage.self) { [weak self] object, _ in
            guard let image = object as? UIImage else { return }
            Task { @MainActor in
                self?.sendImage(image)
            }
        }
    }
}

@MainActor
private final class ConversationTextNoteCell: UICollectionViewCell {
    static let reuseIdentifier = "ConversationTextNoteCell"

    private let avatarImageView = UIImageView()
    private let bubbleView = UIView()
    private let noteLabel = UILabel()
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
        noteLabel.text = text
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
            if isOutgoing {
                make.width.lessThanOrEqualToSuperview().multipliedBy(0.76)
                make.trailing.equalTo(avatarImageView.snp.leading).offset(-10)
                make.leading.greaterThanOrEqualToSuperview().offset(20)
            } else {
                make.width.lessThanOrEqualToSuperview().multipliedBy(0.64)
                make.leading.equalTo(avatarImageView.snp.trailing).offset(10)
                make.trailing.lessThanOrEqualToSuperview().offset(-58)
            }
        }

        timeLabel.snp.remakeConstraints { make in
            make.top.equalTo(bubbleView.snp.bottom).offset(14)
            make.bottom.equalToSuperview()
            if isOutgoing {
                make.leading.equalTo(bubbleView)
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

        noteLabel.font = .monospacedSystemFont(ofSize: 16, weight: .regular)
        noteLabel.textColor = .black
        noteLabel.numberOfLines = 0

        timeLabel.font = .monospacedSystemFont(ofSize: 16, weight: .regular)
        timeLabel.textColor = UIColor(white: 0.62, alpha: 1)

        contentView.addSubview(avatarImageView)
        contentView.addSubview(bubbleView)
        bubbleView.addSubview(noteLabel)
        contentView.addSubview(timeLabel)

        noteLabel.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(UIEdgeInsets(top: 12, left: 10, bottom: 12, right: 10))
        }
    }
}

@MainActor
private final class ConversationImageNoteCell: UICollectionViewCell {
    static let reuseIdentifier = "ConversationImageNoteCell"

    private let avatarImageView = UIImageView()
    private let bubbleView = UIView()
    private let noteImageView = UIImageView()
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
        avatarImageView.isHidden = false
        noteImageView.image = image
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
            make.width.height.equalTo(154)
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
            make.bottom.equalToSuperview()
            if isOutgoing {
                make.leading.equalTo(bubbleView)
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

        bubbleView.layer.cornerRadius = 20
        bubbleView.layer.borderWidth = 7
        bubbleView.layer.borderColor = UIColor.white.cgColor
        bubbleView.clipsToBounds = true

        noteImageView.contentMode = .scaleAspectFill
        noteImageView.clipsToBounds = true

        timeLabel.font = .monospacedSystemFont(ofSize: 16, weight: .regular)
        timeLabel.textColor = UIColor(white: 0.62, alpha: 1)

        contentView.addSubview(avatarImageView)
        contentView.addSubview(bubbleView)
        bubbleView.addSubview(noteImageView)
        contentView.addSubview(timeLabel)

        noteImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
}
