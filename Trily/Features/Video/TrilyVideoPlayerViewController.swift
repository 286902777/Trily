import AVFoundation
import SnapKit
import UIKit

@MainActor
final class TrilyVideoPlayerViewController: UIViewController {
    private let entryID: UUID
    private let videoURL: URL?
    private let fallbackImageName: String
    private let caption: String
    private let authorID: UUID
    private let session: AppSession
    private let memberRepository: MemberRepository
    private let entryRepository: EntryRepository
    private let replyRepository: ReplyRepository
    private let onLogOut: () -> Void

    private let playerContainerView = UIView()
    private let fallbackImageView = UIImageView()
    private let navigationBar = AppNavigationBar()
    private let moreButton = UIButton(type: .custom)
    private let playButton = UIButton(type: .custom)
    private let reactionStack = UIStackView()
    private let reactionIconImageView = UIImageView()
    private let reactionCountLabel = UILabel()
    private let replyCountLabel = UILabel()
    private let profileStack = UIStackView()
    private let avatarContainerView = UIView()
    private let avatarImageView = UIImageView(image: UIImage(named: "home_avatar"))
    private let connectButton = UIButton(type: .custom)
    private let authorLabel = UILabel()
    private let captionLabel = UILabel()

    private var player: AVPlayer?
    private var playerLayer: AVPlayerLayer?
    private var endObserver: NSObjectProtocol?
    private var controlsHideTimer: Timer?
    private var isPlaying = false
    private var didReachPlaybackEnd = false

    init(
        entryID: UUID,
        videoURL: URL?,
        fallbackImageName: String,
        caption: String,
        authorID: UUID,
        session: AppSession,
        memberRepository: MemberRepository,
        entryRepository: EntryRepository,
        replyRepository: ReplyRepository,
        onLogOut: @escaping () -> Void
    ) {
        self.entryID = entryID
        self.videoURL = videoURL
        self.fallbackImageName = fallbackImageName
        self.caption = caption
        self.authorID = authorID
        self.session = session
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
        setupView()
        setupPlayerIfNeeded()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        playerLayer?.frame = playerContainerView.bounds
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refreshReactionState()
        refreshReplyCount()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        startPlayback()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        pausePlayback()
        controlsHideTimer?.invalidate()
        controlsHideTimer = nil
    }

    deinit {
        controlsHideTimer?.invalidate()
        if let endObserver {
            NotificationCenter.default.removeObserver(endObserver)
        }
    }

    private func setupView() {
        view.backgroundColor = UIColor(red: 0.05, green: 0.02, blue: 0.06, alpha: 1)
        setupPlayerContainer()
        setupNavigation()
        setupPlayButton()
        setupReactions()
        setupProfileInfo()
    }

    private func setupPlayerContainer() {
        fallbackImageView.image = UIImage(named: fallbackImageName) ?? UIImage(named: "home_reaction_park")
        fallbackImageView.contentMode = .scaleAspectFill
        fallbackImageView.clipsToBounds = true
        fallbackImageView.alpha = videoURL == nil ? 0.18 : 0

        view.addSubview(playerContainerView)
        playerContainerView.addSubview(fallbackImageView)
        let playbackTapGesture = UITapGestureRecognizer(target: self, action: #selector(handleVideoTapped))
        playbackTapGesture.cancelsTouchesInView = false
        playerContainerView.addGestureRecognizer(playbackTapGesture)

        playerContainerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        fallbackImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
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
        moreButton.isHidden = isOwnAuthor
        moreButton.backgroundColor = UIColor.white.withAlphaComponent(0.22)
        moreButton.layer.cornerRadius = 20
        moreButton.layer.borderWidth = 1
        moreButton.layer.borderColor = UIColor.white.withAlphaComponent(0.18).cgColor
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

    private func setupPlayButton() {
        playButton.setImage(UIImage(named: "play")?.withRenderingMode(.alwaysOriginal), for: .normal)
        playButton.imageView?.contentMode = .scaleAspectFit
        playButton.addTarget(self, action: #selector(togglePlayback), for: .touchUpInside)

        view.addSubview(playButton)
        playButton.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.height.equalTo(60)
        }
    }

    private func setupReactions() {
        reactionStack.axis = .horizontal
        reactionStack.alignment = .center
        reactionStack.spacing = 10

        reactionStack.addArrangedSubview(reactionPill(
            image: UIImage(named: "reaction_un") ?? UIImage(systemName: "heart"),
            text: formattedReactionCount(),
            label: reactionCountLabel,
            imageView: reactionIconImageView,
            action: #selector(toggleReaction)
        ))
        reactionStack.addArrangedSubview(reactionPill(
            image: UIImage(named: "conversation_icon") ?? UIImage(systemName: "note.fill"),
            text: formattedReplyCount(),
            label: replyCountLabel,
            action: #selector(showReplies)
        ))

        view.addSubview(reactionStack)
        reactionStack.snp.makeConstraints { make in
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-20)
            make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-88)
            make.height.equalTo(34)
        }
    }

    private func setupProfileInfo() {
        avatarContainerView.addSubview(avatarImageView)
        avatarContainerView.addSubview(connectButton)

        avatarImageView.contentMode = .scaleAspectFill
        avatarImageView.image = avatarImage()
        avatarImageView.clipsToBounds = true
        avatarImageView.layer.cornerRadius = 20
        avatarImageView.layer.borderWidth = 1
        avatarImageView.layer.borderColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1).cgColor
        avatarImageView.isUserInteractionEnabled = !isOwnAuthor
        avatarImageView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(openProfile)))

        connectButton.setTitle("+", for: .normal)
        connectButton.setTitleColor(.black, for: .normal)
        connectButton.titleLabel?.font = .monospacedSystemFont(ofSize: 19, weight: .bold)
        connectButton.backgroundColor = .white
        connectButton.layer.cornerRadius = 11
        connectButton.addTarget(self, action: #selector(connectAuthor), for: .touchUpInside)
        refreshConnectButton()

        authorLabel.text = author.displayName
        authorLabel.font = .monospacedSystemFont(ofSize: 16, weight: .bold)
        authorLabel.textColor = .white

        captionLabel.text = caption.isEmpty ? "Just had the best random conversation..." : caption
        captionLabel.font = .monospacedSystemFont(ofSize: 13, weight: .regular)
        captionLabel.textColor = .white
        captionLabel.numberOfLines = 1
        captionLabel.lineBreakMode = .byTruncatingTail

        let textStack = UIStackView(arrangedSubviews: [authorLabel, captionLabel])
        textStack.axis = .vertical
        textStack.spacing = 5
        textStack.alignment = .leading

        profileStack.axis = .horizontal
        profileStack.alignment = .center
        profileStack.spacing = 14
        profileStack.addArrangedSubview(avatarContainerView)
        profileStack.addArrangedSubview(textStack)

        view.addSubview(profileStack)
        profileStack.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.trailing.lessThanOrEqualTo(view.safeAreaLayoutGuide).offset(-20)
            make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-28)
        }

        avatarContainerView.snp.makeConstraints { make in
            make.width.equalTo(50)
            make.height.equalTo(56)
        }

        avatarImageView.snp.makeConstraints { make in
            make.leading.top.equalToSuperview()
            make.width.height.equalTo(40)
        }

        connectButton.snp.makeConstraints { make in
            make.centerX.equalTo(avatarImageView)
            make.bottom.equalToSuperview()
            make.width.equalTo(36)
            make.height.equalTo(22)
        }
    }

    private func reactionPill(
        image: UIImage?,
        text: String,
        label providedLabel: UILabel? = nil,
        imageView providedImageView: UIImageView? = nil,
        action: Selector? = nil
    ) -> UIView {
        let container = UIView()
        container.backgroundColor = .white
        container.layer.cornerRadius = 17
        container.layer.masksToBounds = true
        container.isUserInteractionEnabled = true

        if let action {
            let tapGesture = UITapGestureRecognizer(target: self, action: action)
            container.addGestureRecognizer(tapGesture)
        }

        let imageView = providedImageView ?? UIImageView()
        imageView.image = image?.withRenderingMode(.alwaysOriginal)
        imageView.contentMode = .scaleAspectFit

        let label = providedLabel ?? UILabel()
        label.text = text
        label.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        label.textColor = UIColor(red: 0.24, green: 0.24, blue: 0.24, alpha: 1)

        let contentStackView = UIStackView(arrangedSubviews: [imageView, label])
        contentStackView.axis = .horizontal
        contentStackView.alignment = .center
        contentStackView.spacing = 6
        container.addSubview(contentStackView)

        container.snp.makeConstraints { make in
            make.width.equalTo(78)
            make.height.equalTo(34)
        }

        contentStackView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.leading.greaterThanOrEqualToSuperview().offset(8)
            make.trailing.lessThanOrEqualToSuperview().offset(-8)
        }

        imageView.snp.makeConstraints { make in
            make.width.height.equalTo(25)
        }

        return container
    }

    private func setupPlayerIfNeeded() {
        guard let videoURL else {
            showPausedState()
            return
        }

        let player = AVPlayer(url: videoURL)
        let playerLayer = AVPlayerLayer(player: player)
        playerLayer.videoGravity = .resizeAspectFill
        playerContainerView.layer.insertSublayer(playerLayer, at: 0)
        self.player = player
        self.playerLayer = playerLayer

        endObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: player.currentItem,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.finishPlayback()
            }
        }
    }

    private func startPlayback() {
        guard let player else {
            showPausedState()
            return
        }
        if didReachPlaybackEnd {
            didReachPlaybackEnd = false
            player.seek(to: .zero)
        }
        player.play()
        isPlaying = true
        playButton.setImage(UIImage(named: "pause")?.withRenderingMode(.alwaysOriginal), for: .normal)
        showPlaybackControlTemporarily()
    }

    private func pausePlayback() {
        player?.pause()
        showPausedState()
    }

    private func showPausedState() {
        isPlaying = false
        playButton.setImage(UIImage(named: "play")?.withRenderingMode(.alwaysOriginal), for: .normal)
        showPlaybackControlTemporarily()
    }

    private func showPlaybackControlTemporarily() {
        controlsHideTimer?.invalidate()
        playButton.layer.removeAllAnimations()
        playButton.isHidden = false
        UIView.animate(
            withDuration: 0.18,
            delay: 0,
            options: [.beginFromCurrentState, .allowUserInteraction],
            animations: {
                self.playButton.alpha = 1
            }
        )

        let timer = Timer(timeInterval: 3, target: self, selector: #selector(hidePlaybackControl), userInfo: nil, repeats: false)
        controlsHideTimer = timer
        RunLoop.main.add(timer, forMode: .common)
    }

    @objc private func hidePlaybackControl() {
        controlsHideTimer = nil
        UIView.animate(
            withDuration: 0.22,
            delay: 0,
            options: [.beginFromCurrentState, .allowUserInteraction],
            animations: {
                self.playButton.alpha = 0
            },
            completion: { [weak self] finished in
                guard let self, finished, self.playButton.alpha == 0 else { return }
                self.playButton.isHidden = true
            }
        )
    }

    private func finishPlayback() {
        player?.pause()
        didReachPlaybackEnd = true
        isPlaying = false
        controlsHideTimer?.invalidate()
        controlsHideTimer = nil
        playButton.layer.removeAllAnimations()
        playButton.setImage(UIImage(named: "play")?.withRenderingMode(.alwaysOriginal), for: .normal)
        playButton.isHidden = false
        playButton.alpha = 1
    }

    @objc private func togglePlayback() {
        guard player != nil else {
            showToast(title: "Video", note: "Video playback will be available after upload.")
            return
        }

        if isPlaying {
            pausePlayback()
        } else {
            startPlayback()
        }
    }

    @objc private func handleVideoTapped() {
        showPlaybackControlTemporarily()
    }

    @objc private func showMore() {
        guard GuestAccessGuard.allow(
            session: session,
            presenting: self,
            onLogIn: onLogOut
        ) else { return }

        let controller = TrilyModerationActionsViewController(
            currentMemberID: session.currentMember?.id,
            targetMemberID: authorID,
            memberRepository: memberRepository,
            onShielded: { [weak self] in
                self?.navigationController?.popViewController(animated: true)
            }
        )
        controller.modalPresentationStyle = .overFullScreen
        controller.modalTransitionStyle = .crossDissolve
        present(controller, animated: true)
    }

    @objc private func showReplies() {
        guard GuestAccessGuard.allow(
            session: session,
            presenting: self,
            onLogIn: onLogOut
        ) else { return }

        let controller = TrilyVideoCommentsViewController(
            entryID: entryID,
            session: session,
            memberRepository: memberRepository,
            entryRepository: entryRepository,
            replyRepository: replyRepository,
            onLogIn: onLogOut,
            onRepliesChanged: { [weak self] in
                self?.refreshReplyCount()
            },
            onProfileOpened: { [weak self] in
                self?.pausePlayback()
            }
        )
        controller.modalPresentationStyle = .overFullScreen
        controller.modalTransitionStyle = .crossDissolve
        present(controller, animated: false)
    }

    private func refreshReplyCount() {
        replyCountLabel.text = formattedReplyCount()
    }

    private func refreshReactionState() {
        reactionCountLabel.text = formattedReactionCount()
        guard let memberID = session.currentMember?.id else {
            reactionIconImageView.image = UIImage(named: "reaction_un")
            return
        }
        let isReacted = (try? entryRepository.isEntryReacted(entryID: entryID, memberID: memberID)) ?? false
        updateReactionIcon(isReacted: isReacted)
    }

    @objc private func toggleReaction() {
        guard GuestAccessGuard.allow(
            session: session,
            presenting: self,
            onLogIn: onLogOut
        ) else { return }

        guard let memberID = session.currentMember?.id else {
            showToast(title: "Reaction", note: "Please log in first.")
            return
        }

        do {
            let state = try entryRepository.toggleEntryReaction(entryID: entryID, memberID: memberID)
            reactionCountLabel.text = "\(state.reactionCount)"
            updateReactionIcon(isReacted: state.isReacted)
            NotificationCenter.default.post(name: .trilyEntryReactionChanged, object: state)
        } catch {
            showToast(title: "Reaction", note: "Unable to update the reaction right now.")
        }
    }

    private func updateReactionIcon(isReacted: Bool) {
        let imageName = isReacted ? "reaction" : "reaction_un"
        reactionIconImageView.image = UIImage(named: imageName)?.withRenderingMode(.alwaysOriginal)
    }

    private func formattedReactionCount() -> String {
        let entry = try? entryRepository.fetchEntry(id: entryID)
        let count = entry?.reactionCount ?? 0
        return "\(count)"
    }

    private func formattedReplyCount() -> String {
        let blockedMemberIDs: Set<UUID>
        if let currentMemberID = session.currentMember?.id {
            blockedMemberIDs = (try? memberRepository.blockedMemberIDs(for: currentMemberID)) ?? []
        } else {
            blockedMemberIDs = []
        }
        let count = (try? replyRepository.replyCount(
            entryID: entryID,
            excludingAuthorIDs: blockedMemberIDs
        )) ?? 0
        return "\(count)"
    }

    @objc private func connectAuthor() {
        guard GuestAccessGuard.allow(
            session: session,
            presenting: self,
            onLogIn: onLogOut
        ) else { return }

        guard let currentMemberID = session.currentMember?.id, currentMemberID != authorID else { return }

        connectButton.isEnabled = false
        showLoading(note: "Updating follow...")
        DispatchQueue.main.asyncAfter(deadline: .now() + Double.random(in: 1...2)) { [weak self] in
            guard let self else { return }

            do {
                let isConnected = try memberRepository.isConnected(
                    currentMemberID: currentMemberID,
                    targetMemberID: authorID
                )
                if isConnected {
                    try memberRepository.disconnectMember(currentMemberID: currentMemberID, targetMemberID: authorID)
                } else {
                    try memberRepository.createRelation(from: currentMemberID, to: authorID, type: .connect)
                }
                refreshConnectButton()
                hideLoading()
                connectButton.isEnabled = true
                showToast(
                    title: "Follow",
                    note: isConnected ? "Unfollowed successfully." : "Followed successfully."
                )
            } catch {
                hideLoading()
                connectButton.isEnabled = true
                showToast(title: "Follow", note: "Unable to update this relationship.")
            }
        }
    }

    private func refreshConnectButton() {
        guard let currentMemberID = session.currentMember?.id, currentMemberID != authorID else {
            connectButton.isHidden = true
            return
        }
        connectButton.isHidden = false
        let isConnected = (try? memberRepository.isConnected(
            currentMemberID: currentMemberID,
            targetMemberID: authorID
        )) ?? false
        connectButton.setTitle(isConnected ? "✓" : "+", for: .normal)
    }

    @objc private func openProfile() {
        guard !isOwnAuthor else { return }
        let controller = TrilyPublicProfileViewController(
                name: author.displayName,
                avatarImageName: author.avatarName,
                memberID: author.id,
                session: session,
                memberRepository: memberRepository,
                entryRepository: entryRepository,
                replyRepository: replyRepository,
                onLogOut: onLogOut
            )
        controller.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(controller, animated: true)
    }

    private var author: MemberRecord {
        guard let object = try? memberRepository.member(id: authorID) else {
            return MemberRecord(
                id: authorID,
                account: "",
                email: "",
                displayName: "Apien",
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

    private var isOwnAuthor: Bool {
        session.currentMember?.id == authorID
    }

    private func avatarImage() -> UIImage? {
        UIImage(named: author.avatarName)
            ?? LocalImageStore.image(from: author.avatarName)
            ?? UIImage(named: "home_avatar")
    }
}
