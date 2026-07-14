import AVFoundation
import SnapKit
import UIKit

@MainActor
final class VideoPlaybackViewController: UIViewController {
    private let videoURL: URL?
    private let fallbackImageName: String
    private let caption: String
    private let authorName: String

    private let playerContainerView = UIView()
    private let fallbackImageView = UIImageView()
    private let navigationBar = AppNavigationBar()
    private let moreButton = UIButton(type: .custom)
    private let playButton = UIButton(type: .custom)
    private let reactionStack = UIStackView()
    private let profileStack = UIStackView()
    private let avatarContainerView = UIView()
    private let avatarImageView = UIImageView(image: UIImage(named: "home_avatar"))
    private let followButton = UIButton(type: .custom)
    private let authorLabel = UILabel()
    private let captionLabel = UILabel()

    private var player: AVPlayer?
    private var playerLayer: AVPlayerLayer?
    private var endObserver: NSObjectProtocol?
    private var isPlaying = false

    init(videoURL: URL?, fallbackImageName: String, caption: String, authorName: String) {
        self.videoURL = videoURL
        self.fallbackImageName = fallbackImageName
        self.caption = caption
        self.authorName = authorName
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
        showPausedState()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        pausePlayback()
    }

    deinit {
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
        fallbackImageView.image = UIImage(named: fallbackImageName) ?? UIImage(named: "home_like_park")
        fallbackImageView.contentMode = .scaleAspectFill
        fallbackImageView.clipsToBounds = true
        fallbackImageView.alpha = videoURL == nil ? 0.18 : 0

        view.addSubview(playerContainerView)
        playerContainerView.addSubview(fallbackImageView)
        let playbackTapGesture = UITapGestureRecognizer(target: self, action: #selector(togglePlayback))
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
        playButton.setImage(UIImage(systemName: "play.fill"), for: .normal)
        playButton.tintColor = UIColor(red: 0.30, green: 0.18, blue: 0.22, alpha: 1)
        playButton.backgroundColor = UIColor(red: 0.92, green: 0.67, blue: 0.96, alpha: 1)
        playButton.layer.cornerRadius = 30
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
            image: UIImage(named: "like") ?? UIImage(systemName: "heart.fill"),
            text: "124"
        ))
        reactionStack.addArrangedSubview(reactionPill(
            image: UIImage(named: "chat_icon") ?? UIImage(systemName: "message.fill"),
            text: "124"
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
        avatarContainerView.addSubview(followButton)

        avatarImageView.contentMode = .scaleAspectFill
        avatarImageView.clipsToBounds = true
        avatarImageView.layer.cornerRadius = 18
        avatarImageView.layer.borderWidth = 1
        avatarImageView.layer.borderColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1).cgColor

        followButton.setTitle("+", for: .normal)
        followButton.setTitleColor(.black, for: .normal)
        followButton.titleLabel?.font = .monospacedSystemFont(ofSize: 19, weight: .bold)
        followButton.backgroundColor = .white
        followButton.layer.cornerRadius = 11
        followButton.addTarget(self, action: #selector(followAuthor), for: .touchUpInside)

        authorLabel.text = authorName
        authorLabel.font = .monospacedSystemFont(ofSize: 16, weight: .bold)
        authorLabel.textColor = .white

        captionLabel.text = caption.isEmpty ? "Just had the best random chat..." : caption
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

        followButton.snp.makeConstraints { make in
            make.centerX.equalTo(avatarImageView)
            make.bottom.equalToSuperview()
            make.width.equalTo(36)
            make.height.equalTo(22)
        }
    }

    private func reactionPill(image: UIImage?, text: String) -> UIView {
        let container = UIView()
        container.backgroundColor = .white
        container.layer.cornerRadius = 17
        container.layer.masksToBounds = true

        let imageView = UIImageView(image: image?.withRenderingMode(.alwaysOriginal))
        imageView.contentMode = .scaleAspectFit

        let label = UILabel()
        label.text = text
        label.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        label.textColor = UIColor(red: 0.24, green: 0.24, blue: 0.24, alpha: 1)

        container.addSubview(imageView)
        container.addSubview(label)

        container.snp.makeConstraints { make in
            make.width.equalTo(78)
            make.height.equalTo(34)
        }

        imageView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(9)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(25)
        }

        label.snp.makeConstraints { make in
            make.leading.equalTo(imageView.snp.trailing).offset(6)
            make.centerY.equalToSuperview()
            make.trailing.lessThanOrEqualToSuperview().offset(-8)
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
            Task { @MainActor in
                self?.replay()
            }
        }
    }

    private func startPlayback() {
        guard let player else {
            showPausedState()
            return
        }
        player.play()
        isPlaying = true
        playButton.alpha = 0
        playButton.setImage(UIImage(systemName: "pause.fill"), for: .normal)
    }

    private func pausePlayback() {
        player?.pause()
        showPausedState()
    }

    private func showPausedState() {
        isPlaying = false
        playButton.alpha = 1
        playButton.setImage(UIImage(systemName: "play.fill"), for: .normal)
    }

    private func replay() {
        player?.seek(to: .zero)
        startPlayback()
    }

    @objc private func togglePlayback() {
        guard player != nil else {
            showToast(title: "Video", message: "Video playback will be available after upload.")
            return
        }

        if isPlaying {
            pausePlayback()
        } else {
            startPlayback()
        }
    }

    @objc private func showMore() {
        showToast(title: "Video", message: "More actions will be added later.")
    }

    @objc private func followAuthor() {
        showToast(title: authorName, message: "Follow will be added later.")
    }
}
