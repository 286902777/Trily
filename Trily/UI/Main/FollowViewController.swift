import SnapKit
import UIKit

nonisolated private struct FollowUser: Hashable, Sendable {
    let id = UUID()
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
    private let backgroundImageView = UIImageView(image: UIImage(named: "c_bg"))
    private let backButton = UIButton(type: .system)
    private let titleLabel = UILabel()
    private lazy var collectionView = UICollectionView(frame: .zero, collectionViewLayout: makeLayout())
    private var dataSource: UICollectionViewDiffableDataSource<Int, FollowUser>?

    private var users: [FollowUser] = [
        FollowUser(name: "Apien", bio: "Nice to meet you all.", imageName: "home_like_pool"),
        FollowUser(name: "Apien", bio: "Nice to meet you all.", imageName: "home_like_pool"),
        FollowUser(name: "Apien", bio: "Nice to meet you all.", imageName: "home_like_pool")
    ]

    override var preferredStatusBarStyle: UIStatusBarStyle {
        .lightContent
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
        applySnapshot()
    }

    private func setupView() {
        view.backgroundColor = .black
        setupBackground()
        setupHeader()
        setupCollectionView()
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
        backButton.setImage(UIImage(systemName: "arrow.left"), for: .normal)
        backButton.tintColor = .white
        backButton.backgroundColor = UIColor.white.withAlphaComponent(0.26)
        backButton.layer.cornerRadius = 35
        backButton.layer.borderWidth = 1
        backButton.layer.borderColor = UIColor.white.withAlphaComponent(0.2).cgColor
        backButton.addTarget(self, action: #selector(handleBack), for: .touchUpInside)

        titleLabel.text = "Follow"
        titleLabel.font = .monospacedSystemFont(ofSize: 34, weight: .bold)
        titleLabel.textColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1)

        view.addSubview(backButton)
        view.addSubview(titleLabel)

        backButton.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.top.equalTo(view.safeAreaLayoutGuide).offset(27)
            make.width.height.equalTo(70)
        }

        titleLabel.snp.makeConstraints { make in
            make.leading.equalTo(backButton.snp.trailing).offset(41)
            make.centerY.equalTo(backButton)
            make.trailing.lessThanOrEqualTo(view.safeAreaLayoutGuide).offset(-20)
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
            return cell
        }

        view.addSubview(collectionView)
        collectionView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.top.equalTo(backButton.snp.bottom).offset(50)
            make.bottom.equalToSuperview()
        }
    }

    private func makeLayout() -> UICollectionViewLayout {
        let itemSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1),
            heightDimension: .absolute(97)
        )
        let item = NSCollectionLayoutItem(layoutSize: itemSize)
        let group = NSCollectionLayoutGroup.vertical(layoutSize: itemSize, subitems: [item])
        let section = NSCollectionLayoutSection(group: group)
        section.interGroupSpacing = 21
        section.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 20, bottom: 24, trailing: 20)
        return UICollectionViewCompositionalLayout(section: section)
    }

    private func applySnapshot() {
        var snapshot = NSDiffableDataSourceSnapshot<Int, FollowUser>()
        snapshot.appendSections([0])
        snapshot.appendItems(users)
        dataSource?.apply(snapshot, animatingDifferences: true)
    }

    private func remove(_ user: FollowUser) {
        users.removeAll { $0 == user }
        applySnapshot()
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

    private let cardView = UIView()
    private let avatarImageView = UIImageView()
    private let nameLabel = UILabel()
    private let bioLabel = UILabel()
    private let cancelButton = UIButton(type: .system)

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
    }

    func configure(with user: FollowUser) {
        avatarImageView.image = UIImage(named: user.imageName)
        nameLabel.text = user.name
        bioLabel.text = user.bio
    }

    private func setupView() {
        contentView.backgroundColor = .clear

        cardView.backgroundColor = UIColor(red: 0.10, green: 0.10, blue: 0.10, alpha: 0.92)
        cardView.layer.cornerRadius = 30
        cardView.layer.borderWidth = 1
        cardView.layer.borderColor = UIColor.white.withAlphaComponent(0.12).cgColor
        cardView.layer.shadowColor = UIColor.white.cgColor
        cardView.layer.shadowOpacity = 0.18
        cardView.layer.shadowOffset = CGSize(width: 0, height: 0)
        cardView.layer.shadowRadius = 8

        avatarImageView.contentMode = .scaleAspectFill
        avatarImageView.clipsToBounds = true
        avatarImageView.layer.cornerRadius = 25
        avatarImageView.layer.borderWidth = 2
        avatarImageView.layer.borderColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1).cgColor

        nameLabel.font = .monospacedSystemFont(ofSize: 23, weight: .bold)
        nameLabel.textColor = .white
        nameLabel.adjustsFontSizeToFitWidth = true
        nameLabel.minimumScaleFactor = 0.72

        bioLabel.font = .monospacedSystemFont(ofSize: 18, weight: .regular)
        bioLabel.textColor = .white
        bioLabel.adjustsFontSizeToFitWidth = true
        bioLabel.minimumScaleFactor = 0.72

        cancelButton.setTitle("Cancel", for: .normal)
        cancelButton.setTitleColor(.black, for: .normal)
        cancelButton.titleLabel?.font = .monospacedSystemFont(ofSize: 18, weight: .regular)
        cancelButton.backgroundColor = .white
        cancelButton.layer.cornerRadius = 25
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
            make.leading.equalToSuperview().offset(40)
            make.top.equalToSuperview().offset(22)
            make.width.height.equalTo(50)
        }

        nameLabel.snp.makeConstraints { make in
            make.leading.equalTo(avatarImageView.snp.trailing).offset(30)
            make.top.equalToSuperview().offset(24)
            make.trailing.lessThanOrEqualTo(cancelButton.snp.leading).offset(-16)
        }

        bioLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(41)
            make.trailing.lessThanOrEqualTo(cancelButton.snp.leading).offset(-16)
            make.top.equalTo(nameLabel.snp.bottom).offset(12)
        }

        cancelButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-42)
            make.centerY.equalToSuperview()
            make.width.equalTo(94)
            make.height.equalTo(50)
        }
    }

    @objc private func handleCancel() {
        onCancel?()
    }
}
