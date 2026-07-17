import SnapKit
import UIKit

nonisolated private struct FollowUser: Hashable, Sendable {
    let id: UUID
    let name: String
    let bio: String
    let imageName: String

    nonisolated static func == (lhs: FollowUser, rhs: FollowUser) -> Bool {
        lhs.id == rhs.id
    }

    nonisolated func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

@MainActor
final class FollowViewController: UIViewController {
    private let session: AppSession
    private let userRepository: UserRepository
    private let postRepository: PostRepository
    private let commentRepository: CommentRepository
    private let onLogOut: () -> Void
    private let backgroundImageView = UIImageView(image: UIImage(named: "c_bg"))
    private let navigationBar = AppNavigationBar()
    private lazy var collectionView = UICollectionView(frame: .zero, collectionViewLayout: makeLayout())
    private let emptyView = TEmptyView()
    private var dataSource: UICollectionViewDiffableDataSource<Int, FollowUser>?

    private var users: [FollowUser] = []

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

    override var preferredStatusBarStyle: UIStatusBarStyle {
        .lightContent
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
        loadUsers()
        applySnapshot()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadUsers()
        applySnapshot(animatingDifferences: false)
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
            title: "Follow",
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
        collectionView.showsVerticalScrollIndicator = false
        collectionView.alwaysBounceVertical = true
        collectionView.register(FollowUserCell.self, forCellWithReuseIdentifier: FollowUserCell.reuseIdentifier)

        dataSource = UICollectionViewDiffableDataSource<Int, FollowUser>(
            collectionView: collectionView
        ) { [weak self] (collectionView: UICollectionView, indexPath: IndexPath, user: FollowUser) in
            guard let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: FollowUserCell.reuseIdentifier,
                for: indexPath
            ) as? FollowUserCell else {
                return UICollectionViewCell()
            }
            cell.configure(with: user)
            cell.onCancel = { [weak self] in
                self?.remove(user)
            }
            cell.onAvatarTap = { [weak self] in
                self?.openOtherProfile(name: user.name, avatarImageName: user.imageName, userID: user.id)
            }
            return cell
        }

        view.addSubview(collectionView)
        collectionView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom).offset(16)
            make.bottom.equalToSuperview()
        }
    }

    private func setupEmptyView() {
        view.addSubview(emptyView)
        emptyView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.top.bottom.equalTo(collectionView)
        }
    }

    private func makeLayout() -> UICollectionViewLayout {
        let itemSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1),
            heightDimension: .absolute(78)
        )
        let item = NSCollectionLayoutItem(layoutSize: itemSize)
        let group = NSCollectionLayoutGroup.vertical(layoutSize: itemSize, subitems: [item])
        let section = NSCollectionLayoutSection(group: group)
        section.interGroupSpacing = 20
        section.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 20, bottom: 24, trailing: 20)
        return UICollectionViewCompositionalLayout(section: section)
    }

    private func loadUsers() {
        guard let currentUserID = session.currentUser?.id else {
            users = []
            return
        }
        var seenUserIDs = Set<UUID>()
        users = ((try? userRepository.followingUsers(for: currentUserID)) ?? []).compactMap {
            guard seenUserIDs.insert($0.id).inserted else { return nil }
            return FollowUser(id: $0.id, name: $0.displayName, bio: $0.bio, imageName: $0.avatarName)
        }
    }

    private func applySnapshot(animatingDifferences: Bool = true) {
        var snapshot = NSDiffableDataSourceSnapshot<Int, FollowUser>()
        snapshot.appendSections([0])
        snapshot.appendItems(users)
        dataSource?.apply(snapshot, animatingDifferences: animatingDifferences)
        updateEmptyState()
    }

    private func updateEmptyState() {
        let isEmpty = users.isEmpty
        emptyView.isHidden = !isEmpty
        collectionView.isHidden = isEmpty
    }

    private func remove(_ user: FollowUser) {
        guard let currentUserID = session.currentUser?.id else { return }
        do {
            try userRepository.unfollowUser(currentUserID: currentUserID, targetUserID: user.id)
            users.removeAll { $0 == user }
            applySnapshot()
        } catch {
            showToast(title: "Follow", message: "Unable to update your following list.")
        }
    }

    private func openOtherProfile(name: String, avatarImageName: String, userID: UUID) {
        let controller = OtherProfileViewController(
            name: name,
            avatarImageName: avatarImageName,
            userID: userID,
            session: session,
            userRepository: userRepository,
            postRepository: postRepository,
            commentRepository: commentRepository,
            onLogOut: onLogOut
        )
        controller.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(controller, animated: true)
    }

    @objc private func handleBack() {
        if let navigationController, navigationController.viewControllers.count > 1 {
            navigationController.popViewController(animated: true)
        } else {
            dismiss(animated: true)
        }
    }
}

private final class FollowUserCell: UICollectionViewCell {
    static let reuseIdentifier = "FollowUserCell"

    var onCancel: (() -> Void)?
    var onAvatarTap: (() -> Void)?

    private let cardView = UIView()
    private let avatarImageView = UIImageView()
    private let nameLabel = UILabel()
    private let bioLabel = UILabel()
    private let cancelButton = UIButton(type: .custom)

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        onCancel = nil
        onAvatarTap = nil
    }

    func configure(with user: FollowUser) {
        avatarImageView.image = UIImage(named: user.imageName)
            ?? LocalImageStore.image(from: user.imageName)
            ?? UIImage(named: "home_avatar")
        nameLabel.text = user.name
        bioLabel.text = user.bio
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
        avatarImageView.clipsToBounds = true
        avatarImageView.layer.cornerRadius = 16
        avatarImageView.layer.borderWidth = 1.0
        avatarImageView.layer.borderColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1).cgColor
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

        cancelButton.setTitle("Cancel", for: .normal)
        cancelButton.setTitleColor(.black, for: .normal)
        cancelButton.titleLabel?.font = .monospacedSystemFont(ofSize: 12, weight: .regular)
        cancelButton.titleLabel?.adjustsFontSizeToFitWidth = true
        cancelButton.titleLabel?.minimumScaleFactor = 0.72
        cancelButton.backgroundColor = .white
        cancelButton.layer.cornerRadius = 14
        cancelButton.layer.masksToBounds = true
        cancelButton.addTarget(self, action: #selector(handleCancel), for: .touchUpInside)

        contentView.addSubview(cardView)
        cardView.addSubview(avatarImageView)
        cardView.addSubview(nameLabel)
        cardView.addSubview(bioLabel)
        cardView.addSubview(cancelButton)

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
            make.trailing.lessThanOrEqualTo(cancelButton.snp.leading).offset(-16)
        }

        bioLabel.snp.makeConstraints { make in
            make.leading.equalTo(avatarImageView)
            make.trailing.lessThanOrEqualTo(cancelButton.snp.leading).offset(-16)
            make.top.equalTo(avatarImageView.snp.bottom).offset(10)
        }

        cancelButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-16)
            make.centerY.equalToSuperview()
            make.width.equalTo(64)
            make.height.equalTo(28)
        }
    }

    @objc private func handleCancel() {
        onCancel?()
    }

    @objc private func avatarTapped() {
        onAvatarTap?()
    }
}
