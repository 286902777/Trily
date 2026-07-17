import SnapKit
import UIKit

@MainActor
final class DynamicDetailViewController: UIViewController {
    private let postID: UUID?
    private let session: AppSession?
    private let userRepository: UserRepository?
    private let postRepository: PostRepository?
    private let commentRepository: CommentRepository?

    private var imageNames: [String]
    private var caption: String
    private var authorName: String
    private var authorAvatarName: String
    private var theme: String
    private var likeCount: String
    private var isLiked: Bool
    private var isOwnPost: Bool
    private var post: PostRecord?

    private let backgroundImageView = UIImageView(image: UIImage(named: "c_bg"))
    private let navigationBar = AppNavigationBar()
    private let moreButton = UIButton(type: .custom)
    private let inputBarView = UIView()
    private let messageTextField = UITextField()
    private let sendButton = UIButton(type: .custom)
    private lazy var collectionView = UICollectionView(
        frame: .zero,
        collectionViewLayout: Self.makeLayout()
    )
    private let commentsEmptyView = TEmptyView()
    private var commentsEmptyCenterYConstraint: Constraint?
    private var postLikeObserver: NSObjectProtocol?

    private var comments: [DynamicComment] = []

    init(
        postID: UUID,
        session: AppSession,
        userRepository: UserRepository,
        postRepository: PostRepository,
        commentRepository: CommentRepository
    ) {
        self.postID = postID
        self.session = session
        self.userRepository = userRepository
        self.postRepository = postRepository
        self.commentRepository = commentRepository
        self.imageNames = []
        self.caption = ""
        self.authorName = ""
        self.authorAvatarName = "home_avatar"
        self.theme = "Theme"
        self.likeCount = "0"
        self.isLiked = false
        self.isOwnPost = false
        super.init(nibName: nil, bundle: nil)
    }

    init(
        imageNames: [String],
        caption: String,
        authorName: String,
        likeCount: String = "1.2k",
        isOwnPost: Bool = false
    ) {
        self.postID = nil
        self.session = nil
        self.userRepository = nil
        self.postRepository = nil
        self.commentRepository = nil
        self.imageNames = Array(imageNames.prefix(3))
        self.caption = caption
        self.authorName = authorName
        self.authorAvatarName = "home_avatar"
        self.theme = "Theme"
        self.likeCount = likeCount
        self.isLiked = false
        self.isOwnPost = isOwnPost
        super.init(nibName: nil, bundle: nil)
    }

    init(
        imageName: String,
        caption: String,
        authorName: String,
        likeCount: String = "1.2k",
        isOwnPost: Bool = false
    ) {
        self.postID = nil
        self.session = nil
        self.userRepository = nil
        self.postRepository = nil
        self.commentRepository = nil
        self.imageNames = [imageName]
        self.caption = caption
        self.authorName = authorName
        self.authorAvatarName = "home_avatar"
        self.theme = "Theme"
        self.likeCount = likeCount
        self.isLiked = false
        self.isOwnPost = isOwnPost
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
        setupPostLikeObserver()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        updateCommentsEmptyLayout()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadDatabaseData()
        collectionView.reloadData()
        updateCommentsEmptyState()
    }

    deinit {
        if let postLikeObserver {
            NotificationCenter.default.removeObserver(postLikeObserver)
        }
    }

    private func setupView() {
        view.backgroundColor = .black
        setupBackground()
        setupCollectionView()
        setupNavigation()
        setupInputBar()
        setupCommentsEmptyView()
        updateCommentsEmptyState()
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
        collectionView.contentInsetAdjustmentBehavior = .never
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(DynamicDetailHeaderCell.self, forCellWithReuseIdentifier: DynamicDetailHeaderCell.reuseIdentifier)
        collectionView.register(DynamicCommentCell.self, forCellWithReuseIdentifier: DynamicCommentCell.reuseIdentifier)

        view.addSubview(collectionView)
        collectionView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    private func setupCommentsEmptyView() {
        commentsEmptyView.setImageCenterYOffset(0)
        view.addSubview(commentsEmptyView)
        commentsEmptyView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(160)
            commentsEmptyCenterYConstraint = make.centerY.equalTo(view.snp.top).constraint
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
        moreButton.isHidden = isOwnPost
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
        inputBarView.backgroundColor = UIColor(red: 0.93, green: 0.67, blue: 0.99, alpha: 1)
        inputBarView.layer.cornerRadius = 27
        inputBarView.layer.masksToBounds = true

        messageTextField.attributedPlaceholder = NSAttributedString(
            string: "Say something",
            attributes: [
                .foregroundColor: UIColor.black.withAlphaComponent(0.55),
                .font: UIFont.monospacedSystemFont(ofSize: 14, weight: .regular)
            ]
        )
        messageTextField.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        messageTextField.textColor = .black
        messageTextField.tintColor = .black
        messageTextField.enableKeyboardDismissal(returnKeyType: .send)
        messageTextField.addTarget(self, action: #selector(sendComment), for: .editingDidEndOnExit)

        sendButton.setImage(UIImage(named: "send"), for: .normal)
        sendButton.addTarget(self, action: #selector(sendComment), for: .touchUpInside)

        view.addSubview(inputBarView)
        inputBarView.addSubview(messageTextField)
        inputBarView.addSubview(sendButton)

        inputBarView.snp.makeConstraints { make in
            make.leading.trailing.equalTo(view.safeAreaLayoutGuide).inset(20)
            make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-24)
            make.height.equalTo(54)
        }

        messageTextField.snp.makeConstraints { make in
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
        guard let targetUserID = post?.authorID else { return }
        presentReportAction(targetUserID: targetUserID, shouldCloseDetail: true)
    }

    private func presentReportAction(targetUserID: UUID, shouldCloseDetail: Bool = false) {
        let controller = ReportActionViewController(
            currentUserID: session?.currentUser?.id,
            targetUserID: targetUserID,
            userRepository: userRepository,
            onShielded: { [weak self] in
                guard shouldCloseDetail else { return }
                self?.navigationController?.popViewController(animated: true)
            }
        )
        controller.modalPresentationStyle = .overFullScreen
        controller.modalTransitionStyle = .crossDissolve
        present(controller, animated: true)
    }

    @objc private func sendComment() {
        let message = messageTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !message.isEmpty else { return }

        let indexPath = IndexPath(item: comments.count, section: 1)
        let comment = createComment(message: message)
        comments.append(comment)
        messageTextField.text = nil
        updateCommentsEmptyState()

        collectionView.performBatchUpdates {
            collectionView.insertItems(at: [indexPath])
        } completion: { [weak self] _ in
            self?.collectionView.scrollToItem(at: indexPath, at: .bottom, animated: true)
        }
    }

    private func updateCommentsEmptyState() {
        commentsEmptyView.isHidden = !comments.isEmpty
    }

    private func loadDatabaseData() {
        guard let postID,
              let postRepository,
              let userRepository,
              let commentRepository else {
            return
        }

        guard let post = try? postRepository.fetchPost(id: postID) else {
            return
        }

        self.post = post
        imageNames = Array(LocalImageStore.postImageIdentifiers(from: post.imageName).prefix(3))
        caption = post.content
        theme = post.theme
        likeCount = "\(post.likeCount)"
        if let currentUserID = session?.currentUser?.id {
            isLiked = (try? postRepository.isPostLiked(postID: post.id, userID: currentUserID)) ?? false
        } else {
            isLiked = false
        }
        isOwnPost = post.authorID == session?.currentUser?.id

        if let authorObject = try? userRepository.user(id: post.authorID) {
            let author = userRepository.record(from: authorObject)
            authorName = author.displayName
            authorAvatarName = author.avatarName
        }

        let commentRecords = (try? commentRepository.fetchComments(postID: postID)) ?? []
        comments = commentRecords.map { record in
            let user = (try? userRepository.user(id: record.authorID)).map(userRepository.record(from:))
            return DynamicComment(
                authorID: record.authorID,
                authorName: user?.displayName ?? "Apien",
                avatarName: user?.avatarName ?? "home_avatar",
                message: record.content,
                isOwn: record.authorID == session?.currentUser?.id
            )
        }
    }

    private func setupPostLikeObserver() {
        postLikeObserver = NotificationCenter.default.addObserver(
            forName: .trilyPostLikeChanged,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            Task { @MainActor [weak self] in
                guard let self else { return }
                if let state = notification.object as? PostLikeState,
                   state.postID != self.postID {
                    return
                }
                self.loadDatabaseData()
                self.collectionView.reloadSections(IndexSet(integer: 0))
            }
        }
    }

    private func createComment(message: String) -> DynamicComment {
        guard let postID,
              let currentUser = session?.currentUser,
              let commentRepository else {
            return DynamicComment(
                authorID: session?.currentUser?.id,
                authorName: "You",
                avatarName: session?.currentUser?.avatarName ?? "home_avatar",
                message: message,
                isOwn: true
            )
        }

        let record = try? commentRepository.createComment(
            postID: postID,
            authorID: currentUser.id,
            content: message
        )
        return DynamicComment(
            authorID: record?.authorID ?? currentUser.id,
            authorName: currentUser.displayName.isEmpty ? "You" : currentUser.displayName,
            avatarName: currentUser.avatarName,
            message: record?.content ?? message,
            isOwn: true
        )
    }

    private func updateCommentsEmptyLayout() {
        guard comments.isEmpty,
              let headerCell = collectionView.cellForItem(at: IndexPath(item: 0, section: 0)) as? DynamicDetailHeaderCell else {
            return
        }
        let commentsTop = headerCell.commentsTitleLabel.convert(
            headerCell.commentsTitleLabel.bounds,
            to: view
        ).maxY
        let commentsBottom = inputBarView.frame.minY - 12
        guard commentsBottom > commentsTop else { return }
        commentsEmptyCenterYConstraint?.update(offset: (commentsTop + commentsBottom) / 2)
    }

    private func openCommentAuthorProfile(_ comment: DynamicComment) {
        guard !comment.isOwn,
              let authorID = comment.authorID,
              authorID != session?.currentUser?.id else {
            return
        }

        let controller = OtherProfileViewController(
            name: comment.authorName,
            avatarImageName: comment.avatarName,
            userID: authorID,
            session: session,
            userRepository: userRepository,
            postRepository: postRepository,
            commentRepository: commentRepository
        )
        controller.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(controller, animated: true)
    }

}

extension DynamicDetailViewController: UICollectionViewDelegate {
    func collectionView(
        _ collectionView: UICollectionView,
        willDisplay cell: UICollectionViewCell,
        forItemAt indexPath: IndexPath
    ) {
        guard indexPath.section == 0, comments.isEmpty else { return }
        DispatchQueue.main.async { [weak self] in
            self?.updateCommentsEmptyLayout()
        }
    }
}

extension DynamicDetailViewController: UICollectionViewDataSource {
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        2
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        section == 0 ? 1 : comments.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if indexPath.section == 0 {
            guard let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: DynamicDetailHeaderCell.reuseIdentifier,
                for: indexPath
            ) as? DynamicDetailHeaderCell else {
                return UICollectionViewCell()
            }
            cell.configure(
                imageNames: imageNames,
                caption: caption,
                authorName: authorName,
                avatarName: authorAvatarName,
                theme: theme,
                likeCount: likeCount,
                isLiked: isLiked
            )
            return cell
        }

        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: DynamicCommentCell.reuseIdentifier,
            for: indexPath
        ) as? DynamicCommentCell else {
            return UICollectionViewCell()
        }
        let comment = comments[indexPath.item]
        cell.configure(
            with: comment,
            onAvatarTapped: { [weak self] in
                self?.openCommentAuthorProfile(comment)
            },
            onMoreTapped: { [weak self] in
                guard let targetUserID = comment.authorID else { return }
                self?.presentReportAction(targetUserID: targetUserID)
            }
        )
        return cell
    }
}

private struct DynamicComment {
    let authorID: UUID?
    let authorName: String
    let avatarName: String
    let message: String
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
    private let likeIconImageView = UIImageView(image: UIImage(named: "like_un"))
    private let likeCountLabel = UILabel()
    private let tagStackView = UIStackView()
    fileprivate let commentsTitleLabel = UILabel()
    private let leadingLineView = UIView()
    private let trailingLineView = UIView()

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
        likeCountLabel.text = nil
    }

    func configure(
        imageNames: [String],
        caption: String,
        authorName: String,
        avatarName: String,
        theme: String,
        likeCount: String,
        isLiked: Bool
    ) {
        let displayImageNames = imageNames.isEmpty ? ["home_like_castle"] : Array(imageNames.prefix(3))
        configureCovers(displayImageNames)
        configureIndicators(count: displayImageNames.count, currentIndex: 0)
        configureTags(theme: theme)
        avatarImageView.image = Self.avatarImage(for: avatarName)
        authorLabel.text = authorName.isEmpty ? "Apien" : authorName
        captionLabel.text = caption.isEmpty ? "Just had the best random chat tonight. Sometimes..." : caption
        likeCountLabel.text = likeCount
        likeIconImageView.image = UIImage(named: isLiked ? "like" : "like_un")?.withRenderingMode(.alwaysOriginal)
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

        authorLabel.textColor = .white
        authorLabel.font = .monospacedSystemFont(ofSize: 16, weight: .bold)
        authorLabel.adjustsFontSizeToFitWidth = true
        authorLabel.minimumScaleFactor = 0.72

        captionLabel.textColor = .white
        captionLabel.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        captionLabel.numberOfLines = 2
        captionLabel.lineBreakMode = .byTruncatingTail

        likeIconImageView.contentMode = .scaleAspectFit
        likeCountLabel.textColor = .white
        likeCountLabel.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        likeCountLabel.textAlignment = .center

        tagStackView.axis = .horizontal
        tagStackView.alignment = .center
        tagStackView.distribution = .fill
        tagStackView.spacing = 7

        commentsTitleLabel.text = "Comments"
        commentsTitleLabel.textColor = .white
        commentsTitleLabel.font = .monospacedSystemFont(ofSize: 16, weight: .bold)

        leadingLineView.backgroundColor = .white.withAlphaComponent(0.9)
        trailingLineView.backgroundColor = .white.withAlphaComponent(0.9)

        contentView.addSubview(coverScrollView)
        coverScrollView.addSubview(coverStackView)
        contentView.addSubview(pageIndicatorStackView)
        contentView.addSubview(avatarImageView)
        contentView.addSubview(authorLabel)
        contentView.addSubview(captionLabel)
        contentView.addSubview(likeIconImageView)
        contentView.addSubview(likeCountLabel)
        contentView.addSubview(tagStackView)
        contentView.addSubview(leadingLineView)
        contentView.addSubview(commentsTitleLabel)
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
            make.trailing.equalTo(likeIconImageView.snp.leading).offset(-16)
        }

        likeIconImageView.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-33)
            make.top.equalTo(captionLabel).offset(2)
            make.width.height.equalTo(28)
        }

        likeCountLabel.snp.makeConstraints { make in
            make.centerX.equalTo(likeIconImageView)
            make.top.equalTo(likeIconImageView.snp.bottom).offset(8)
        }

        tagStackView.snp.makeConstraints { make in
            make.leading.equalTo(captionLabel)
            make.trailing.lessThanOrEqualToSuperview().offset(-16)
            make.top.equalTo(captionLabel.snp.bottom).offset(20)
            make.height.equalTo(32)
        }

        commentsTitleLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(58)
            make.top.equalTo(tagStackView.snp.bottom).offset(24)
        }

        leadingLineView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(20)
            make.trailing.equalTo(commentsTitleLabel.snp.leading).offset(-8)
            make.centerY.equalTo(commentsTitleLabel)
            make.height.equalTo(1)
        }

        trailingLineView.snp.makeConstraints { make in
            make.leading.equalTo(commentsTitleLabel.snp.trailing).offset(8)
            make.trailing.equalToSuperview().offset(-20)
            make.centerY.equalTo(commentsTitleLabel)
            make.height.equalTo(1)
        }

        trailingLineView.snp.makeConstraints { make in
            make.bottom.equalToSuperview()
        }
    }

    private static func makeTagLabel() -> UILabel {
        let label = UILabel()
        label.textColor = UIColor(red: 0.25, green: 0.12, blue: 0.13, alpha: 1)
        label.font = .monospacedSystemFont(ofSize: 12, weight: .regular)
        label.textAlignment = .center
        label.backgroundColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1)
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
        let label = Self.makeTagLabel()
        label.text = title
        tagStackView.addArrangedSubview(label)
        label.snp.makeConstraints { make in
            make.width.greaterThanOrEqualTo(88)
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
        return UIImage(named: imageName) ?? UIImage(named: "home_like_castle") ?? UIImage(named: "home_like_park")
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
private final class DynamicCommentCell: UICollectionViewCell {
    static let reuseIdentifier = "DynamicCommentCell"

    private let containerView = UIView()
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
        with comment: DynamicComment,
        onAvatarTapped: @escaping () -> Void,
        onMoreTapped: @escaping () -> Void
    ) {
        avatarImageView.image = Self.avatarImage(for: comment.avatarName)
        avatarImageView.isUserInteractionEnabled = !comment.isOwn
        nameLabel.text = comment.authorName
        messageLabel.text = comment.message
        moreButton.isHidden = comment.isOwn
        self.onAvatarTapped = comment.isOwn ? nil : onAvatarTapped
        self.onMoreTapped = onMoreTapped
    }

    private func setupView() {
        contentView.backgroundColor = .clear

        containerView.backgroundColor = UIColor(red: 0.11, green: 0.12, blue: 0.10, alpha: 0.95)
        containerView.layer.cornerRadius = 16
        containerView.layer.borderWidth = 1
        containerView.layer.borderColor = UIColor.white.withAlphaComponent(0.10).cgColor
        containerView.layer.shadowColor = UIColor.white.cgColor
        containerView.layer.shadowOpacity = 0.16
        containerView.layer.shadowOffset = CGSize(width: 0, height: 0)
        containerView.layer.shadowRadius = 8

        avatarImageView.contentMode = .scaleAspectFill
        avatarImageView.clipsToBounds = true
        avatarImageView.layer.cornerRadius = 16
        avatarImageView.layer.borderWidth = 1.2
        avatarImageView.layer.borderColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1).cgColor
        avatarImageView.isUserInteractionEnabled = true
        avatarImageView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(handleAvatarTapped)))

        nameLabel.textColor = .white
        nameLabel.font = .monospacedSystemFont(ofSize: 16, weight: .bold)

        messageLabel.textColor = .white
        messageLabel.font = .monospacedSystemFont(ofSize: 12, weight: .regular)

        moreButton.setImage(UIImage(named: "com_cell_more")?.withRenderingMode(.alwaysOriginal), for: .normal)
        moreButton.imageView?.contentMode = .scaleAspectFit
        moreButton.addTarget(self, action: #selector(handleMoreTapped), for: .touchUpInside)

        contentView.addSubview(containerView)
        containerView.addSubview(avatarImageView)
        containerView.addSubview(nameLabel)
        containerView.addSubview(messageLabel)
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

        messageLabel.snp.makeConstraints { make in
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
