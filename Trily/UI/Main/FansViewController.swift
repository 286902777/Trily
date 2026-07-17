import SnapKit
import UIKit

private struct FanItem: Hashable {
    let id: UUID
    let name: String
    let bio: String
    let avatarName: String
    var isFollowing: Bool
}

@MainActor
final class FansViewController: UIViewController, UICollectionViewDataSource {
    private let session: AppSession
    private let userRepository: UserRepository
    private let postRepository: PostRepository
    private let commentRepository: CommentRepository
    private let onLogOut: () -> Void
    private let backgroundImageView = UIImageView(image: UIImage(named: "c_bg"))
    private let navigationBar = AppNavigationBar()
    private let emptyView = TEmptyView()
    private lazy var collectionView = UICollectionView(
        frame: .zero,
        collectionViewLayout: Self.makeLayout()
    )

    private var fans: [FanItem] = []

    init(
        session: AppSession,
        userRepository: UserRepository,
        postRepository: PostRepository,
        commentRepository: CommentRepository,
        onLogOut: @escaping () -> Void
    ) {
        self.session = session
        self.userRepository = userRepository
        self.postRepository = postRepository
        self.commentRepository = commentRepository
        self.onLogOut = onLogOut
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        loadFans()
        setupView()
        updateEmptyState()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadFans()
        collectionView.reloadData()
        updateEmptyState()
    }

    private func setupView() {
        view.backgroundColor = .black
        setupBackground()
        setupHeader()
        setupCollectionView()
        setupEmptyView()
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
            title: "Fans",
            showsBackButton: true,
            style: .darkTitle,
            onBack: { [weak self] in
                self?.handleBack()
            }
        )

        view.addSubview(navigationBar)
        navigationBar.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.top.equalTo(view.safeAreaLayoutGuide).offset(12)
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-20)
        }
    }

    private func setupCollectionView() {
        collectionView.backgroundColor = .clear
        collectionView.alwaysBounceVertical = true
        collectionView.showsVerticalScrollIndicator = false
        collectionView.dataSource = self
        collectionView.register(FanCell.self, forCellWithReuseIdentifier: FanCell.reuseIdentifier)

        view.addSubview(collectionView)
        collectionView.snp.makeConstraints { make in
            make.leading.trailing.bottom.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom).offset(16)
        }
    }

    private func setupEmptyView() {
        view.addSubview(emptyView)
        emptyView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.top.equalTo(collectionView)
            make.bottom.equalToSuperview()
        }
    }

    private static func makeLayout() -> UICollectionViewLayout {
        let itemSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1),
            heightDimension: .absolute(78)
        )
        let item = NSCollectionLayoutItem(layoutSize: itemSize)
        let group = NSCollectionLayoutGroup.vertical(layoutSize: itemSize, subitems: [item])
        let section = NSCollectionLayoutSection(group: group)
        section.interGroupSpacing = 20
        section.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 20, bottom: 36, trailing: 20)
        return UICollectionViewCompositionalLayout(section: section)
    }

    private func updateEmptyState() {
        emptyView.isHidden = !fans.isEmpty
        collectionView.isHidden = fans.isEmpty
    }

    private func loadFans() {
        guard let currentUserID = session.currentUser?.id else {
            fans = []
            return
        }
        let records = (try? userRepository.followerUsers(for: currentUserID)) ?? []
        fans = records.map { user in
            FanItem(
                id: user.id,
                name: user.displayName,
                bio: user.bio,
                avatarName: user.avatarName,
                isFollowing: (try? userRepository.isFollowing(
                    currentUserID: currentUserID,
                    targetUserID: user.id
                )) ?? false
            )
        }
    }

    @objc private func handleBack() {
        if let navigationController, navigationController.viewControllers.count > 1 {
            navigationController.popViewController(animated: true)
        } else {
            dismiss(animated: true)
        }
    }

    private func toggleFollow(at indexPath: IndexPath) {
        guard fans.indices.contains(indexPath.item),
              let currentUserID = session.currentUser?.id else { return }
        let fan = fans[indexPath.item]

        do {
            if fan.isFollowing {
                try userRepository.unfollowUser(currentUserID: currentUserID, targetUserID: fan.id)
            } else {
                try userRepository.createRelation(from: currentUserID, to: fan.id, type: .follow)
            }
            fans[indexPath.item].isFollowing.toggle()
        } catch {
            showToast(title: "Fans", message: "Unable to update this relationship.")
            return
        }

        if let cell = collectionView.cellForItem(at: indexPath) as? FanCell {
            cell.configure(with: fans[indexPath.item])
        }
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        fans.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: FanCell.reuseIdentifier,
            for: indexPath
        ) as? FanCell else {
            return UICollectionViewCell()
        }

        cell.configure(with: fans[indexPath.item])
        cell.onFollow = { [weak self, weak collectionView, weak cell] in
            guard let self, let collectionView, let cell else { return }
            guard let currentIndexPath = collectionView.indexPath(for: cell) else { return }
            self.toggleFollow(at: currentIndexPath)
        }
        cell.onAvatarTap = { [weak self, weak collectionView, weak cell] in
            guard let self, let collectionView, let cell else { return }
            guard let currentIndexPath = collectionView.indexPath(for: cell), self.fans.indices.contains(currentIndexPath.item) else { return }
            self.openOtherProfile(item: self.fans[currentIndexPath.item])
        }
        return cell
    }

    private func openOtherProfile(item: FanItem) {
        let controller = OtherProfileViewController(
            name: item.name,
            avatarImageName: item.avatarName,
            userID: item.id,
            session: session,
            userRepository: userRepository,
            postRepository: postRepository,
            commentRepository: commentRepository,
            onLogOut: onLogOut
        )
        controller.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(controller, animated: true)
    }
}

@MainActor
private final class FanCell: UICollectionViewCell {
    static let reuseIdentifier = "FanCell"

    var onFollow: (() -> Void)?
    var onAvatarTap: (() -> Void)?

    private let cardView = UIView()
    private let avatarImageView = UIImageView(image: UIImage(named: "home_avatar"))
    private let nameLabel = UILabel()
    private let bioLabel = UILabel()
    private let followButton = UIButton(type: .custom)

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        onFollow = nil
        onAvatarTap = nil
    }

    func configure(with item: FanItem) {
        avatarImageView.image = UIImage(named: item.avatarName)
            ?? LocalImageStore.image(from: item.avatarName)
            ?? UIImage(named: "home_avatar")
        nameLabel.text = item.name
        bioLabel.text = item.bio
        followButton.setTitle(item.isFollowing ? "Following" : "Follow", for: .normal)
        followButton.backgroundColor = item.isFollowing ? UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1) : .white
    }

    private func setupView() {
        contentView.backgroundColor = .clear

        cardView.backgroundColor = UIColor(red: 0.11, green: 0.12, blue: 0.11, alpha: 0.92)
        cardView.layer.cornerRadius = 20
        cardView.layer.borderWidth = 1
        cardView.layer.borderColor = UIColor.white.withAlphaComponent(0.12).cgColor
        cardView.layer.shadowColor = UIColor.white.cgColor
        cardView.layer.shadowOpacity = 0.16
        cardView.layer.shadowOffset = CGSize(width: 0, height: 0)
        cardView.layer.shadowRadius = 8

        avatarImageView.backgroundColor = UIColor(red: 0.38, green: 0.68, blue: 0.72, alpha: 1)
        avatarImageView.contentMode = .scaleAspectFill
        avatarImageView.layer.cornerRadius = 16
        avatarImageView.layer.borderWidth = 1.0
        avatarImageView.layer.borderColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1).cgColor
        avatarImageView.clipsToBounds = true
        avatarImageView.isUserInteractionEnabled = true
        avatarImageView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(avatarTapped)))

        nameLabel.font = .monospacedSystemFont(ofSize: 16, weight: .bold)
        nameLabel.textColor = .white
        nameLabel.adjustsFontSizeToFitWidth = true
        nameLabel.minimumScaleFactor = 0.78

        bioLabel.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        bioLabel.textColor = .white
        bioLabel.adjustsFontSizeToFitWidth = true
        bioLabel.minimumScaleFactor = 0.72

        configureFollowButton()

        contentView.addSubview(cardView)
        cardView.addSubview(avatarImageView)
        cardView.addSubview(nameLabel)
        cardView.addSubview(bioLabel)
        cardView.addSubview(followButton)

        cardView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        avatarImageView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(16)
            make.top.equalTo(10)
            make.width.height.equalTo(32)
        }

        nameLabel.snp.makeConstraints { make in
            make.leading.equalTo(avatarImageView.snp.trailing).offset(12)
            make.centerY.equalTo(avatarImageView)
            make.trailing.lessThanOrEqualTo(followButton.snp.leading).offset(-16)
        }

        bioLabel.snp.makeConstraints { make in
            make.leading.equalTo(avatarImageView)
            make.trailing.lessThanOrEqualTo(followButton.snp.leading).offset(-16)
            make.top.equalTo(avatarImageView.snp.bottom).offset(10)
        }

        followButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-16)
            make.centerY.equalToSuperview()
            make.height.equalTo(28)
        }
    }

    private func configureFollowButton() {
        followButton.titleLabel?.adjustsFontSizeToFitWidth = true
        followButton.titleLabel?.minimumScaleFactor = 0.72
        var configuration = UIButton.Configuration.plain()
        configuration.baseForegroundColor = .black
        configuration.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 12, bottom: 0, trailing: 12)
        configuration.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attributes in
            var attributes = attributes
            attributes.font = .monospacedSystemFont(ofSize: 12, weight: .regular)
            return attributes
        }
        followButton.configuration = configuration
        followButton.setContentHuggingPriority(.required, for: .horizontal)
        followButton.setContentCompressionResistancePriority(.required, for: .horizontal)
        followButton.backgroundColor = .white
        followButton.layer.cornerRadius = 14
        followButton.layer.masksToBounds = true
        followButton.addTarget(self, action: #selector(follow), for: .touchUpInside)
    }

    @objc private func follow() {
        onFollow?()
    }

    @objc private func avatarTapped() {
        onAvatarTap?()
    }
}
