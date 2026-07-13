import SnapKit
import UIKit

private struct BlacklistItem: Hashable {
    let id = UUID()
    let name: String
    let bio: String
}

@MainActor
final class BlacklistViewController: UIViewController, UICollectionViewDataSource {
    private let backgroundImageView = UIImageView(image: UIImage(named: "c_bg"))
    private let backButton = UIButton(type: .system)
    private let titleLabel = UILabel()
    private let emptyView = TEmptyView()
    private lazy var collectionView = UICollectionView(
        frame: .zero,
        collectionViewLayout: Self.makeLayout()
    )

    private var items: [BlacklistItem] = [
        BlacklistItem(name: "Apien", bio: "Nice to meet you all."),
        BlacklistItem(name: "Apien", bio: "Nice to meet you all."),
        BlacklistItem(name: "Apien", bio: "Nice to meet you all.")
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

        titleLabel.text = "Blacklist"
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
        collectionView.register(BlacklistCell.self, forCellWithReuseIdentifier: BlacklistCell.reuseIdentifier)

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
        emptyView.isHidden = !items.isEmpty
        collectionView.isHidden = items.isEmpty
    }

    @objc private func handleBack() {
        if let navigationController, navigationController.viewControllers.count > 1 {
            navigationController.popViewController(animated: true)
        } else {
            dismiss(animated: true)
        }
    }

    private func removeItem(at indexPath: IndexPath) {
        guard indexPath.item < items.count else { return }
        collectionView.performBatchUpdates {
            items.remove(at: indexPath.item)
            collectionView.deleteItems(at: [indexPath])
        } completion: { [weak self] _ in
            self?.updateEmptyState()
        }
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        items.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: BlacklistCell.reuseIdentifier,
            for: indexPath
        ) as? BlacklistCell else {
            return UICollectionViewCell()
        }

        cell.configure(with: items[indexPath.item])
        cell.onRemove = { [weak self, weak collectionView, weak cell] in
            guard let self, let collectionView, let cell else { return }
            guard let currentIndexPath = collectionView.indexPath(for: cell) else { return }
            self.removeItem(at: currentIndexPath)
        }
        return cell
    }
}

@MainActor
private final class BlacklistCell: UICollectionViewCell {
    static let reuseIdentifier = "BlacklistCell"

    var onRemove: (() -> Void)?

    private let cardView = UIView()
    private let avatarImageView = UIImageView(image: UIImage(named: "home_avatar"))
    private let nameLabel = UILabel()
    private let bioLabel = UILabel()
    private let removeButton = UIButton(type: .custom)

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        onRemove = nil
    }

    func configure(with item: BlacklistItem) {
        nameLabel.text = item.name
        bioLabel.text = item.bio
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

        configureRemoveButton()

        contentView.addSubview(cardView)
        cardView.addSubview(avatarImageView)
        cardView.addSubview(nameLabel)
        cardView.addSubview(bioLabel)
        cardView.addSubview(removeButton)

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
            make.trailing.lessThanOrEqualTo(removeButton.snp.leading).offset(-16)
        }

        bioLabel.snp.makeConstraints { make in
            make.leading.equalTo(avatarImageView)
            make.trailing.lessThanOrEqualTo(removeButton.snp.leading).offset(-16)
            make.bottom.equalToSuperview().offset(-20)
        }

        removeButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-40)
            make.centerY.equalToSuperview()
            make.width.equalTo(100)
            make.height.equalTo(48)
        }
    }

    private func configureRemoveButton() {
        removeButton.setTitle("Remove", for: .normal)
        removeButton.setTitleColor(.black, for: .normal)
        removeButton.titleLabel?.font = .monospacedSystemFont(ofSize: 18, weight: .regular)
        removeButton.titleLabel?.adjustsFontSizeToFitWidth = true
        removeButton.titleLabel?.minimumScaleFactor = 0.72
        removeButton.backgroundColor = .white
        removeButton.layer.cornerRadius = 24
        removeButton.layer.masksToBounds = true
        removeButton.addTarget(self, action: #selector(remove), for: .touchUpInside)
    }

    @objc private func remove() {
        onRemove?()
    }
}
