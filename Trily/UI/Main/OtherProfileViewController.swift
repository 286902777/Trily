import SnapKit
import UIKit

private struct OtherProfilePostItem: Hashable {
    let id: UUID
    let type: PostType
    let imageName: String
    let authorName: String
    let authorAvatarName: String
    let themeText: String
    let likeCount: Int64
    let commentCount: Int64
    let isLiked: Bool
}

@MainActor
final class OtherProfileViewController: UIViewController, UICollectionViewDataSource {
    private let session: AppSession?
    private let name: String
    private let avatarImageName: String
    private let userID: UUID?
    private let userRepository: UserRepository?
    private let postRepository: PostRepository?
    private let commentRepository: CommentRepository?
    private let onLogOut: () -> Void
    private var fallbackCoreDataStack: CoreDataStack?
    private var fallbackSession: AppSession?
    private var fallbackUserRepository: UserRepository?
    private var fallbackPostRepository: PostRepository?
    private var fallbackCommentRepository: CommentRepository?
    private var resolvedMessageRepository: MessageRepository?
    private var profileUser: UserRecord?

    private let backgroundImageView = UIImageView(image: UIImage(named: "c_bg"))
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
    private let followLabel = UILabel()
    private let bioLabel = UILabel()
    private let chatButton = UIButton(type: .custom)
    private let postTitleLabel = UILabel()
    private lazy var collectionView = UICollectionView(frame: .zero, collectionViewLayout: Self.makeLayout())
    private let emptyView = TEmptyView()
    private var postLikeObserver: NSObjectProtocol?

    private var posts: [OtherProfilePostItem] = []

    init(
        name: String = "Apien",
        avatarImageName: String = "home_avatar",
        userID: UUID? = nil,
        session: AppSession? = nil,
        userRepository: UserRepository? = nil,
        postRepository: PostRepository? = nil,
        commentRepository: CommentRepository? = nil,
        onLogOut: @escaping () -> Void = {}
    ) {
        self.session = session
        self.name = name
        self.avatarImageName = avatarImageName
        self.userID = userID
        self.userRepository = userRepository
        self.postRepository = postRepository
        self.commentRepository = commentRepository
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
        loadProfileUser()
        loadPosts()
        setupView()
        setupPostLikeObserver()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadProfileUser()
        loadPosts()
        collectionView.reloadData()
        updateEmptyState()
        refreshProfileContent()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        headerGradientLayer.frame = headerOverlayView.bounds
    }

    deinit {
        if let postLikeObserver {
            NotificationCenter.default.removeObserver(postLikeObserver)
        }
    }

    private func setupView() {
        view.backgroundColor = .black
        setupBackground()
        setupHeaderBackground()
        setupNavigation()
        setupProfileHeader()
        setupStatsAndBio()
        setupPostList()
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
            UIColor.black.withAlphaComponent(0).cgColor,
            UIColor.black.withAlphaComponent(0.7).cgColor
        ]
        headerGradientLayer.locations = [0, 1]
        headerGradientLayer.startPoint = CGPoint(x: 0.5, y: 0)
        headerGradientLayer.endPoint = CGPoint(x: 0.5, y: 1)
        headerOverlayView.layer.addSublayer(headerGradientLayer)

        view.addSubview(headerImageView)
        headerImageView.addSubview(headerOverlayView)

        headerImageView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
            make.height.equalTo(244)
        }

        headerOverlayView.snp.makeConstraints { make in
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

        moreButton.setImage(UIImage(named: "icon_more_nav")?.withRenderingMode(.alwaysOriginal), for: .normal)
        moreButton.imageView?.contentMode = .scaleAspectFit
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
        addButton.addTarget(self, action: #selector(followUser), for: .touchUpInside)

        nameLabel.text = profileDisplayName
        nameLabel.font = .monospacedSystemFont(ofSize: 20, weight: .bold)
        nameLabel.textColor = .white
        nameLabel.textAlignment = .center

        view.addSubview(avatarImageView)
        view.addSubview(addButton)
        view.addSubview(nameLabel)

        avatarImageView.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(58)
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
        bioLabel.textColor = .white
        bioLabel.numberOfLines = 2

        chatButton.setTitle("Chat", for: .normal)
        chatButton.setTitleColor(UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1), for: .normal)
        chatButton.titleLabel?.font = .monospacedSystemFont(ofSize: 20, weight: .bold)
        chatButton.setImage(UIImage(named: "other_chat"), for: .normal)
        chatButton.imageEdgeInsets = UIEdgeInsets(top: 0, left: -6, bottom: 0, right: 6)
        chatButton.backgroundColor = UIColor.white.withAlphaComponent(0.16)
        chatButton.layer.cornerRadius = 25
        chatButton.layer.borderWidth = 1
        chatButton.layer.borderColor = UIColor.white.withAlphaComponent(0.16).cgColor
        chatButton.layer.shadowColor = UIColor.white.cgColor
        chatButton.layer.shadowOpacity = 0.18
        chatButton.layer.shadowOffset = .zero
        chatButton.layer.shadowRadius = 8
        chatButton.addTarget(self, action: #selector(openChat), for: .touchUpInside)

        [worksLabel, fansLabel, followLabel].forEach {
            $0.textAlignment = .center
            $0.numberOfLines = 2
            view.addSubview($0)
        }
        view.addSubview(bioLabel)
        view.addSubview(chatButton)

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

        followLabel.snp.makeConstraints { make in
            make.centerY.equalTo(fansLabel)
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-20)
            make.width.equalTo(92)
        }

        bioLabel.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.top.equalTo(fansLabel.snp.bottom).offset(34)
            make.trailing.lessThanOrEqualTo(chatButton.snp.leading).offset(-18)
        }

        chatButton.snp.makeConstraints { make in
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-20)
            make.centerY.equalTo(bioLabel)
            make.width.equalTo(118)
            make.height.equalTo(52)
        }

        refreshProfileContent()
    }

    private func setupPostList() {
        postTitleLabel.text = "Post"
        postTitleLabel.font = .boldSystemFont(ofSize: 26)
        postTitleLabel.textColor = .white

        collectionView.backgroundColor = .clear
        collectionView.alwaysBounceVertical = true
        collectionView.showsVerticalScrollIndicator = false
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(OtherProfilePostCell.self, forCellWithReuseIdentifier: OtherProfilePostCell.reuseIdentifier)

        view.addSubview(postTitleLabel)
        view.addSubview(collectionView)

        postTitleLabel.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.top.equalTo(bioLabel.snp.bottom).offset(48)
        }

        collectionView.snp.makeConstraints { make in
            make.leading.trailing.bottom.equalToSuperview()
            make.top.equalTo(postTitleLabel.snp.bottom).offset(14)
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
        let isEmpty = posts.isEmpty
        emptyView.isHidden = !isEmpty
        collectionView.isHidden = isEmpty
    }

    private func loadPosts() {
        guard let repositories = activeRepositories() else {
            posts = []
            return
        }

        let targetID = profileUser?.id ?? userID ?? resolvedUserID()
        guard let targetID else {
            posts = []
            return
        }

        let records = (try? repositories.post.fetchPosts(authorID: targetID)) ?? []
        let currentUserID = activeSession(userRepository: repositories.user)?.currentUser?.id
        posts = records.map { record in
            OtherProfilePostItem(
                id: record.id,
                type: record.type,
                imageName: record.imageName,
                authorName: profileDisplayName,
                authorAvatarName: profileAvatarName,
                themeText: "# \(record.theme)",
                likeCount: record.likeCount,
                commentCount: record.commentCount,
                isLiked: currentUserID.map { currentUserID in
                    (try? repositories.post.isPostLiked(postID: record.id, userID: currentUserID)) ?? false
                } ?? false
            )
        }
    }

    private func setupPostLikeObserver() {
        postLikeObserver = NotificationCenter.default.addObserver(
            forName: .trilyPostLikeChanged,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.loadPosts()
                self?.collectionView.reloadData()
                self?.refreshProfileContent()
            }
        }
    }

    private func loadProfileUser() {
        guard let repositories = activeRepositories() else { return }

        if let userID, let object = try? repositories.user.user(id: userID) {
            profileUser = repositories.user.record(from: object)
            return
        }

        guard let object = try? repositories.user.user(displayName: name) else { return }
        profileUser = repositories.user.record(from: object)
    }

    private func resolvedUserID() -> UUID? {
        guard let repositories = activeRepositories(),
              let object = try? repositories.user.user(displayName: name) else {
            return nil
        }
        return repositories.user.record(from: object).id
    }

    private func activeRepositories() -> (user: UserRepository, post: PostRepository, comment: CommentRepository)? {
        if let userRepository, let postRepository, let commentRepository {
            return (userRepository, postRepository, commentRepository)
        }

        if let fallbackUserRepository, let fallbackPostRepository, let fallbackCommentRepository {
            return (fallbackUserRepository, fallbackPostRepository, fallbackCommentRepository)
        }

        let stack = CoreDataStack()
        fallbackCoreDataStack = stack
        fallbackUserRepository = UserRepository(context: stack.viewContext)
        fallbackPostRepository = PostRepository(context: stack.viewContext)
        fallbackCommentRepository = CommentRepository(context: stack.viewContext)

        guard let fallbackUserRepository, let fallbackPostRepository, let fallbackCommentRepository else { return nil }
        return (fallbackUserRepository, fallbackPostRepository, fallbackCommentRepository)
    }

    private func activeSession(userRepository: UserRepository) -> AppSession? {
        if let session { return session }
        if let fallbackSession { return fallbackSession }

        let restoredSession = AppSession()
        guard let userID = restoredSession.persistedUserID,
              let object = try? userRepository.user(id: userID) else {
            return nil
        }
        restoredSession.currentUser = userRepository.record(from: object)
        fallbackSession = restoredSession
        return restoredSession
    }

    private func activeMessageRepository(userRepository: UserRepository) -> MessageRepository {
        if let resolvedMessageRepository {
            return resolvedMessageRepository
        }
        let repository = MessageRepository(context: userRepository.managedObjectContext)
        resolvedMessageRepository = repository
        return repository
    }

    private func openPost(_ item: OtherProfilePostItem) {
        guard let repositories = activeRepositories(),
              let activeSession = activeSession(userRepository: repositories.user),
              let post = try? repositories.post.fetchPost(id: item.id) else {
            return
        }

        let controller: UIViewController
        switch post.type {
        case .video:
            controller = VideoPlaybackViewController(
                postID: post.id,
                videoURL: LocalVideoStore.localVideoURL(from: post.imageName),
                fallbackImageName: post.imageName,
                caption: post.content,
                authorID: post.authorID,
                session: activeSession,
                userRepository: repositories.user,
                postRepository: repositories.post,
                commentRepository: repositories.comment,
                onLogOut: onLogOut
            )
        case .dynamic:
            controller = DynamicDetailViewController(
                postID: post.id,
                session: activeSession,
                userRepository: repositories.user,
                postRepository: repositories.post,
                commentRepository: repositories.comment
            )
        }
        controller.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(controller, animated: true)
    }

    private var profileDisplayName: String {
        let displayName = profileUser?.displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        return displayName?.isEmpty == false ? displayName ?? name : name
    }

    private var profileBio: String {
        let bio = profileUser?.bio.trimmingCharacters(in: .whitespacesAndNewlines)
        if profileUser != nil {
            return bio ?? ""
        }
        return "Life is a journey, embrace it."
    }

    private var profileAvatarName: String {
        let storedAvatarName = profileUser?.avatarName.trimmingCharacters(in: .whitespacesAndNewlines)
        return storedAvatarName?.isEmpty == false ? storedAvatarName ?? avatarImageName : avatarImageName
    }

    private func profileAvatarImage() -> UIImage? {
        UIImage(named: profileAvatarName)
            ?? LocalImageStore.image(from: profileAvatarName)
            ?? UIImage(named: "home_avatar")
    }

    private func profileStats() -> (works: String, fans: String, follow: String) {
        let worksText = "\(posts.count)"
        guard let targetID = profileUser?.id ?? userID,
              let repositories = activeRepositories(),
              let stats = try? repositories.user.profileStats(for: targetID) else {
            return (worksText, "0", "0")
        }

        return (worksText, "\(stats.followerCount)", "\(stats.followingCount)")
    }

    private func refreshProfileContent() {
        let stats = profileStats()
        headerImageView.image = profileAvatarImage()
        avatarImageView.image = profileAvatarImage()
        nameLabel.text = profileDisplayName
        worksLabel.attributedText = statText(value: stats.works, title: "Works")
        fansLabel.attributedText = statText(value: stats.fans, title: "Fans")
        followLabel.attributedText = statText(value: stats.follow, title: "Follow")
        bioLabel.text = profileBio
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
                .foregroundColor: UIColor.white
            ]
        )
        attributed.addAttributes(
            [.font: UIFont.monospacedSystemFont(ofSize: 20, weight: .bold)],
            range: (text as NSString).range(of: value)
        )
        return attributed
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        posts.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: OtherProfilePostCell.reuseIdentifier,
            for: indexPath
        ) as? OtherProfilePostCell else {
            return UICollectionViewCell()
        }
        cell.configure(with: posts[indexPath.item]) { [weak self] in
            self?.showMore()
        }
        return cell
    }

    @objc private func showMore() {
        guard let repositories = activeRepositories() else { return }
        let controller = ReportActionViewController(
            currentUserID: activeSession(userRepository: repositories.user)?.currentUser?.id,
            targetUserID: profileUser?.id ?? userID ?? resolvedUserID(),
            userRepository: repositories.user,
            onShielded: { [weak self] in
                self?.navigationController?.popViewController(animated: true)
            }
        )
        controller.modalPresentationStyle = .overFullScreen
        controller.modalTransitionStyle = .crossDissolve
        present(controller, animated: true)
    }

    @objc private func followUser() {
        showToast(title: profileDisplayName, message: "Follow will be added later.")
    }

    @objc private func openChat() {
        guard let repositories = activeRepositories(),
              let activeSession = activeSession(userRepository: repositories.user),
              let currentUserID = activeSession.currentUser?.id,
              let targetUserID = profileUser?.id ?? userID ?? resolvedUserID(),
              targetUserID != currentUserID else {
            showToast(title: "Chat", message: "Unable to open this conversation.")
            return
        }

        let messageRepository = activeMessageRepository(userRepository: repositories.user)
        guard (try? repositories.user.isBlocked(
            currentUserID: currentUserID,
            targetUserID: targetUserID
        )) != true else {
            showToast(title: "Chat", message: "This user is in your blacklist.")
            return
        }
        guard let thread = try? messageRepository.findOrCreateThread(
            currentUserID: currentUserID,
            otherUserID: targetUserID
        ) else {
            showToast(title: "Chat", message: "Unable to open this conversation.")
            return
        }

        let controller = MessageDetailViewController(
            threadID: thread.id,
            otherUserID: targetUserID,
            session: activeSession,
            userRepository: repositories.user,
            postRepository: repositories.post,
            commentRepository: repositories.comment,
            messageRepository: messageRepository,
            onLogOut: onLogOut
        )
        controller.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(controller, animated: true)
    }
}

extension OtherProfileViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard posts.indices.contains(indexPath.item) else { return }
        collectionView.deselectItem(at: indexPath, animated: true)
        openPost(posts[indexPath.item])
    }
}

private final class OtherProfilePostCell: UICollectionViewCell {
    static let reuseIdentifier = "OtherProfilePostCell"

    private let cardView = UIView()
    private let headerAvatarImageView = UIImageView(image: UIImage(named: "home_avatar"))
    private let authorLabel = UILabel()
    private let moreButton = UIButton(type: .custom)
    private let imageView = UIImageView()
    private let likePill = OtherProfileMetricPill(imageName: "like_un")
    private let commentPill = OtherProfileMetricPill(imageName: "chat_cell_c")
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

    func configure(with item: OtherProfilePostItem, onMoreTapped: @escaping () -> Void) {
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
        likePill.configure(text: "\(item.likeCount)", imageName: item.isLiked ? "like" : "like_un")
        commentPill.configure(text: "\(item.commentCount)")
        themeLabel.text = item.themeText
        self.onMoreTapped = onMoreTapped
    }

    private func setupView() {
        contentView.backgroundColor = .clear

        cardView.backgroundColor = UIColor.white.withAlphaComponent(0.18)
        cardView.layer.cornerRadius = 18
        cardView.layer.borderWidth = 1
        cardView.layer.borderColor = UIColor.white.withAlphaComponent(0.18).cgColor
        cardView.layer.shadowColor = UIColor.white.cgColor
        cardView.layer.shadowOpacity = 0.18
        cardView.layer.shadowOffset = .zero
        cardView.layer.shadowRadius = 8

        headerAvatarImageView.contentMode = .scaleAspectFill
        headerAvatarImageView.clipsToBounds = true
        headerAvatarImageView.layer.cornerRadius = 16
        headerAvatarImageView.layer.borderWidth = 1
        headerAvatarImageView.layer.borderColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1).cgColor

        authorLabel.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        authorLabel.textColor = .white

        moreButton.setImage(UIImage(named: "com_cell_more")?.withRenderingMode(.alwaysOriginal), for: .normal)
        moreButton.imageView?.contentMode = .scaleAspectFit
        moreButton.addTarget(self, action: #selector(handleMoreTapped), for: .touchUpInside)

        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.backgroundColor = UIColor(red: 0.31, green: 0.46, blue: 0.24, alpha: 1)
        imageView.layer.cornerRadius = 12

        themeLabel.font = .monospacedSystemFont(ofSize: 13, weight: .regular)
        themeLabel.textColor = .white

        contentView.addSubview(cardView)
        cardView.addSubview(headerAvatarImageView)
        cardView.addSubview(authorLabel)
        cardView.addSubview(moreButton)
        cardView.addSubview(imageView)
        cardView.addSubview(likePill)
        cardView.addSubview(commentPill)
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

        commentPill.snp.makeConstraints { make in
            make.trailing.equalTo(imageView).offset(-10)
            make.bottom.equalTo(imageView).offset(-10)
            make.height.equalTo(34)
        }

        likePill.snp.makeConstraints { make in
            make.trailing.equalTo(commentPill.snp.leading).offset(-8)
            make.centerY.equalTo(commentPill)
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
            make.center.equalToSuperview()
            make.leading.greaterThanOrEqualToSuperview().offset(9)
            make.trailing.lessThanOrEqualToSuperview().offset(-9)
        }

        imageView.snp.makeConstraints { make in
            make.width.height.equalTo(22)
        }
    }
}
