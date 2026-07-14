import SnapKit
import UIKit

private struct MessageCardItem {
    let name: String
    let message: String
    let unreadCount: Int64
}

@MainActor
final class MessageListViewController: UIViewController, UICollectionViewDataSource {
    private let messageRepository: MessageRepository
    private let backgroundImageView = UIImageView(image: UIImage(named: "c_bg"))
    private let titleLabel = UILabel()
    private lazy var collectionView = UICollectionView(
        frame: .zero,
        collectionViewLayout: Self.makeLayout()
    )
    private var items: [MessageCardItem] = []

    init(messageRepository: MessageRepository) {
        self.messageRepository = messageRepository
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        loadItems()
        setupView()
    }

    private func setupView() {
        view.backgroundColor = .black
        setupBackground()
        setupTitle()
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

    private func setupTitle() {
        titleLabel.text = "Chat"
        titleLabel.font = .monospacedSystemFont(ofSize: 18, weight: .bold)
        titleLabel.textColor = .white

        view.addSubview(titleLabel)
        titleLabel.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.top.equalTo(view.safeAreaLayoutGuide).offset(24)
        }
    }

    private func setupCollectionView() {
        collectionView.backgroundColor = .clear
        collectionView.alwaysBounceVertical = true
        collectionView.showsVerticalScrollIndicator = false
        collectionView.contentInsetAdjustmentBehavior = .never
        collectionView.dataSource = self
        collectionView.register(MessageCardCell.self, forCellWithReuseIdentifier: MessageCardCell.reuseIdentifier)

        view.addSubview(collectionView)
        collectionView.snp.makeConstraints { make in
            make.leading.trailing.bottom.equalToSuperview()
            make.top.equalTo(titleLabel.snp.bottom).offset(22)
        }
    }

    private func loadItems() {
        let threads = (try? messageRepository.fetchThreads()) ?? []
        items = threads.map {
            MessageCardItem(
                name: "Thomson",
                message: $0.lastMessageText.isEmpty ? Self.defaultMessage : $0.lastMessageText,
                unreadCount: $0.unreadCount
            )
        }

        while items.count < 6 {
            let shouldShowUnread = items.count != 3
            items.append(
                MessageCardItem(
                    name: "Thomson",
                    message: Self.defaultMessage,
                    unreadCount: shouldShowUnread ? 1 : 0
                )
            )
        }
    }

    private static let defaultMessage = "Hello, I'm very glad to meet you. Your video is really wonderful."

    private static func makeLayout() -> UICollectionViewLayout {
        let itemSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1),
            heightDimension: .fractionalHeight(1)
        )
        let item = NSCollectionLayoutItem(layoutSize: itemSize)

        let groupSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1),
            heightDimension: .absolute(218)
        )
        let group = NSCollectionLayoutGroup.horizontal(layoutSize: groupSize, subitem: item, count: 2)
        group.interItemSpacing = .fixed(22)

        let section = NSCollectionLayoutSection(group: group)
        section.interGroupSpacing = 16
        section.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 20, bottom: 24, trailing: 20)
        return UICollectionViewCompositionalLayout(section: section)
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        items.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: MessageCardCell.reuseIdentifier,
            for: indexPath
        ) as? MessageCardCell else {
            return UICollectionViewCell()
        }
        cell.configure(with: items[indexPath.item])
        cell.onChat = { [weak self] in
            self?.showMessageDetail()
        }
        return cell
    }

    private func showMessageDetail() {
        let viewController = MessageDetailViewController()
        viewController.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(viewController, animated: true)
    }
}

@MainActor
private final class MessageCardCell: UICollectionViewCell {
    static let reuseIdentifier = "MessageCardCell"

    var onChat: (() -> Void)?

    private let cardView = UIView()
    private let avatarImageView = UIImageView(image: UIImage(named: "home_avatar"))
    private let nameLabel = UILabel()
    private let bubbleView = UIView()
    private let messageLabel = UILabel()
    private let unreadBadgeLabel = UILabel()
    private let chatButton = UIButton(type: .custom)
    private let chatIconView = UIImageView(image: UIImage(systemName: "heart.fill"))

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        onChat = nil
        unreadBadgeLabel.isHidden = true
        unreadBadgeLabel.text = nil
    }

    func configure(with item: MessageCardItem) {
        nameLabel.text = item.name
        messageLabel.text = item.message
        unreadBadgeLabel.text = item.unreadCount > 99 ? "99+" : "\(item.unreadCount)"
        unreadBadgeLabel.isHidden = item.unreadCount <= 0
    }

    private func setupView() {
        contentView.backgroundColor = .clear

        cardView.backgroundColor = UIColor(red: 0.10, green: 0.11, blue: 0.10, alpha: 0.94)
        cardView.layer.cornerRadius = 18
        cardView.layer.borderWidth = 1
        cardView.layer.borderColor = UIColor.white.withAlphaComponent(0.12).cgColor
        cardView.layer.shadowColor = UIColor.white.cgColor
        cardView.layer.shadowOpacity = 0.16
        cardView.layer.shadowOffset = CGSize(width: 0, height: 0)
        cardView.layer.shadowRadius = 8

        avatarImageView.contentMode = .scaleAspectFill
        avatarImageView.layer.cornerRadius = 23
        avatarImageView.layer.borderWidth = 1
        avatarImageView.layer.borderColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1).cgColor
        avatarImageView.clipsToBounds = true

        nameLabel.font = .monospacedSystemFont(ofSize: 15, weight: .regular)
        nameLabel.textColor = .white
        nameLabel.textAlignment = .center

        bubbleView.backgroundColor = .white
        bubbleView.layer.cornerRadius = 9
        bubbleView.layer.masksToBounds = true

        messageLabel.font = .monospacedSystemFont(ofSize: 10, weight: .regular)
        messageLabel.textColor = UIColor(red: 0.13, green: 0.13, blue: 0.13, alpha: 1)
        messageLabel.numberOfLines = 4

        unreadBadgeLabel.backgroundColor = .red
        unreadBadgeLabel.textColor = .white
        unreadBadgeLabel.font = .monospacedSystemFont(ofSize: 8, weight: .bold)
        unreadBadgeLabel.textAlignment = .center
        unreadBadgeLabel.layer.cornerRadius = 7
        unreadBadgeLabel.layer.masksToBounds = true
        unreadBadgeLabel.isHidden = true

        chatButton.setTitle("Chat", for: .normal)
        chatButton.setTitleColor(UIColor(red: 0.20, green: 0.17, blue: 0.24, alpha: 1), for: .normal)
        chatButton.titleLabel?.font = .monospacedSystemFont(ofSize: 12, weight: .bold)
        chatButton.backgroundColor = UIColor(red: 0.92, green: 0.66, blue: 0.98, alpha: 1)
        chatButton.layer.cornerRadius = 14
        chatButton.addTarget(self, action: #selector(chat), for: .touchUpInside)

        chatIconView.tintColor = UIColor(red: 0.20, green: 0.17, blue: 0.24, alpha: 1)
        chatIconView.contentMode = .scaleAspectFit

        contentView.addSubview(cardView)
        cardView.addSubview(avatarImageView)
        cardView.addSubview(nameLabel)
        cardView.addSubview(bubbleView)
        bubbleView.addSubview(messageLabel)
        cardView.addSubview(unreadBadgeLabel)
        cardView.addSubview(chatButton)
        chatButton.addSubview(chatIconView)

        cardView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        avatarImageView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().offset(9)
            make.width.height.equalTo(46)
        }

        nameLabel.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(10)
            make.top.equalTo(avatarImageView.snp.bottom).offset(10)
        }

        bubbleView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(10)
            make.top.equalTo(nameLabel.snp.bottom).offset(10)
            make.height.equalTo(76)
        }

        messageLabel.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8))
        }

        unreadBadgeLabel.snp.makeConstraints { make in
            make.trailing.equalTo(bubbleView).offset(-4)
            make.top.equalTo(bubbleView).offset(-7)
            make.width.height.equalTo(14)
        }

        chatButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(bubbleView.snp.bottom).offset(12)
            make.width.equalTo(86)
            make.height.equalTo(28)
            make.bottom.lessThanOrEqualToSuperview().offset(-10)
        }

        chatIconView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(17)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(13)
        }
    }

    @objc private func chat() {
        onChat?()
    }
}
