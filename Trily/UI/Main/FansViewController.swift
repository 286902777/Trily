import SnapKit
import UIKit

private struct FanItem: Hashable {
    let id = UUID()
    let name: String
    let bio: String
    var isFollowing: Bool
}

@MainActor
final class FansViewController: UIViewController, UICollectionViewDataSource {
    private let backgroundImageView = UIImageView(image: UIImage(named: "c_bg"))
    private let backButton = UIButton(type: .system)
    private let titleLabel = UILabel()
    private let emptyView = TEmptyView()
    private lazy var collectionView = UICollectionView(
        frame: .zero,
        collectionViewLayout: Self.makeLayout()
    )

    private var fans: [FanItem] = [
        FanItem(name: "Apien", bio: "Nice to meet you all.", isFollowing: false),
        FanItem(name: "Apien", bio: "Nice to meet you all.", isFollowing: false),
        FanItem(name: "Apien", bio: "Nice to meet you all.", isFollowing: false)
    ]

    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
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
        backButton.setImage(UIImage(systemName: "arrow.left"), for: .normal)
        backButton.tintColor = .white
        backButton.backgroundColor = UIColor.white.withAlphaComponent(0.26)
        backButton.layer.cornerRadius = 26
        backButton.layer.borderWidth = 1
        backButton.layer.borderColor = UIColor.white.withAlphaComponent(0.22).cgColor
        backButton.layer.shadowColor = UIColor.black.cgColor
        backButton.layer.shadowOpacity = 0.25
        backButton.layer.shadowOffset = CGSize(width: 0, height: 4)
        backButton.layer.shadowRadius = 10
        backButton.addTarget(self, action: #selector(handleBack), for: .touchUpInside)

        titleLabel.text = "Fans"
        titleLabel.font = .monospacedSystemFont(ofSize: 34, weight: .bold)
        titleLabel.textColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1)
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.78

        view.addSubview(backButton)
        view.addSubview(titleLabel)

        backButton.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.top.equalTo(view.safeAreaLayoutGuide).offset(48)
            make.width.height.equalTo(52)
        }

        titleLabel.snp.makeConstraints { make in
            make.leading.equalTo(backButton.snp.trailing).offset(40)
            make.centerY.equalTo(backButton)
            make.trailing.lessThanOrEqualTo(view.safeAreaLayoutGuide).offset(-20)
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
            make.top.equalTo(backButton.snp.bottom).offset(50)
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
            heightDimension: .absolute(96)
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

    @objc private func handleBack() {
        if let navigationController, navigationController.viewControllers.count > 1 {
            navigationController.popViewController(animated: true)
        } else {
            dismiss(animated: true)
        }
    }

    private func toggleFollow(at indexPath: IndexPath) {
        guard indexPath.item < fans.count else { return }
        fans[indexPath.item].isFollowing.toggle()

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
        return cell
    }
}

@MainActor
private final class FanCell: UICollectionViewCell {
    static let reuseIdentifier = "FanCell"

    var onFollow: (() -> Void)?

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
    }

    func configure(with item: FanItem) {
        nameLabel.text = item.name
        bioLabel.text = item.bio
        followButton.setTitle(item.isFollowing ? "Following" : "Follow", for: .normal)
        followButton.backgroundColor = item.isFollowing ? UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1) : .white
    }

    private func setupView() {
        contentView.backgroundColor = .clear

        cardView.backgroundColor = UIColor(red: 0.11, green: 0.12, blue: 0.11, alpha: 0.92)
        cardView.layer.cornerRadius = 28
        cardView.layer.borderWidth = 1
        cardView.layer.borderColor = UIColor.white.withAlphaComponent(0.12).cgColor
        cardView.layer.shadowColor = UIColor.white.cgColor
        cardView.layer.shadowOpacity = 0.16
        cardView.layer.shadowOffset = CGSize(width: 0, height: 0)
        cardView.layer.shadowRadius = 8

        avatarImageView.backgroundColor = UIColor(red: 0.38, green: 0.68, blue: 0.72, alpha: 1)
        avatarImageView.contentMode = .scaleAspectFill
        avatarImageView.layer.cornerRadius = 23
        avatarImageView.layer.borderWidth = 1.5
        avatarImageView.layer.borderColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1).cgColor
        avatarImageView.clipsToBounds = true

        nameLabel.font = .monospacedSystemFont(ofSize: 22, weight: .bold)
        nameLabel.textColor = .white
        nameLabel.adjustsFontSizeToFitWidth = true
        nameLabel.minimumScaleFactor = 0.78

        bioLabel.font = .monospacedSystemFont(ofSize: 18, weight: .regular)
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
            make.leading.equalToSuperview().offset(40)
            make.top.equalToSuperview().offset(24)
            make.width.height.equalTo(46)
        }

        nameLabel.snp.makeConstraints { make in
            make.leading.equalTo(avatarImageView.snp.trailing).offset(22)
            make.top.equalToSuperview().offset(26)
            make.trailing.lessThanOrEqualTo(followButton.snp.leading).offset(-16)
        }

        bioLabel.snp.makeConstraints { make in
            make.leading.equalTo(avatarImageView)
            make.trailing.lessThanOrEqualTo(followButton.snp.leading).offset(-16)
            make.bottom.equalToSuperview().offset(-20)
        }

        followButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-40)
            make.centerY.equalToSuperview()
            make.width.equalTo(100)
            make.height.equalTo(48)
        }
    }

    private func configureFollowButton() {
        followButton.setTitleColor(.black, for: .normal)
        followButton.titleLabel?.font = .monospacedSystemFont(ofSize: 18, weight: .regular)
        followButton.titleLabel?.adjustsFontSizeToFitWidth = true
        followButton.titleLabel?.minimumScaleFactor = 0.72
        followButton.backgroundColor = .white
        followButton.layer.cornerRadius = 24
        followButton.layer.masksToBounds = true
        followButton.addTarget(self, action: #selector(follow), for: .touchUpInside)
    }

    @objc private func follow() {
        onFollow?()
    }
}
