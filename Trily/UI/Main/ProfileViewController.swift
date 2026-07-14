import SnapKit
import UIKit

private struct ProfileWorkItem {
    let title: String
    let showsTheme: Bool
    let showsPlayButton: Bool
    let backgroundColor: UIColor
    let accentColor: UIColor
}

@MainActor
final class ProfileViewController: UIViewController, UICollectionViewDataSource {
    private let session: AppSession
    private let userRepository: UserRepository
    private let headerImageView = UIImageView()
    private let headerOverlayView = UIView()
    private let walletButton = UIButton(type: .custom)
    private let settingsButton = UIButton(type: .custom)
    private let avatarImageView = UIImageView()
    private let nameLabel = UILabel()
    private let bioLabel = UILabel()
    private let fansLabel = UILabel()
    private let followLabel = UILabel()
    private let worksHeaderView = UIStackView()
    private lazy var collectionView = UICollectionView(
        frame: .zero,
        collectionViewLayout: Self.makeWorksLayout()
    )

    private let works: [ProfileWorkItem] = [
        ProfileWorkItem(
            title: "The meaning of traveling lies in encountering a different version of oneself.",
            showsTheme: false,
            showsPlayButton: false,
            backgroundColor: UIColor(red: 0.56, green: 0.36, blue: 0.34, alpha: 1),
            accentColor: UIColor(red: 0.78, green: 0.18, blue: 0.22, alpha: 1)
        ),
        ProfileWorkItem(
            title: "The meaning of traveling lies in encountering a different version of oneself.",
            showsTheme: true,
            showsPlayButton: true,
            backgroundColor: UIColor(red: 0.22, green: 0.48, blue: 0.58, alpha: 1),
            accentColor: UIColor(red: 0.91, green: 0.94, blue: 0.42, alpha: 1)
        ),
        ProfileWorkItem(
            title: "The meaning of traveling lies in encountering a different version of oneself.",
            showsTheme: true,
            showsPlayButton: false,
            backgroundColor: UIColor(red: 0.31, green: 0.45, blue: 0.24, alpha: 1),
            accentColor: UIColor(red: 0.94, green: 0.44, blue: 0.36, alpha: 1)
        )
    ]

    init(session: AppSession, userRepository: UserRepository) {
        self.session = session
        self.userRepository = userRepository
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
        configureProfile()
    }

    private func setupView() {
        view.backgroundColor = .black
        setupHeader()
        setupProfileInfo()
        setupWorksHeader()
        setupCollectionView()
    }

    private func setupHeader() {
        headerImageView.backgroundColor = UIColor(red: 0.18, green: 0.22, blue: 0.12, alpha: 1)
        headerImageView.contentMode = .scaleAspectFill
        headerImageView.clipsToBounds = true

        headerOverlayView.backgroundColor = UIColor.black.withAlphaComponent(0.42)

        walletButton.setImage(UIImage(named: "group_10"), for: .normal)
        walletButton.accessibilityLabel = "Wallet"
        walletButton.addTarget(self, action: #selector(openWallet), for: .touchUpInside)
        settingsButton.setImage(UIImage(named: "group_03"), for: .normal)
        settingsButton.accessibilityLabel = "Setting"
        settingsButton.addTarget(self, action: #selector(openSettings), for: .touchUpInside)

        view.addSubview(headerImageView)
        headerImageView.addSubview(headerOverlayView)
        view.addSubview(walletButton)
        view.addSubview(settingsButton)

        headerImageView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
            make.height.equalTo(262)
        }

        headerOverlayView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        settingsButton.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(24)
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-20)
            make.width.height.equalTo(50)
        }

        walletButton.snp.makeConstraints { make in
            make.centerY.equalTo(settingsButton)
            make.trailing.equalTo(settingsButton.snp.leading).offset(-18)
            make.width.height.equalTo(50)
        }
    }

    private func setupProfileInfo() {
        avatarImageView.backgroundColor = UIColor(red: 0.88, green: 1.0, blue: 0.38, alpha: 1)
        avatarImageView.layer.cornerRadius = 36
        avatarImageView.layer.borderWidth = 1
        avatarImageView.layer.borderColor = UIColor(red: 0.88, green: 1.0, blue: 0.38, alpha: 1).cgColor
        avatarImageView.clipsToBounds = true

        nameLabel.font = .monospacedSystemFont(ofSize: 19, weight: .bold)
        nameLabel.textColor = .white

        bioLabel.font = .monospacedSystemFont(ofSize: 12, weight: .regular)
        bioLabel.textColor = .white
        bioLabel.numberOfLines = 3

        fansLabel.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        fansLabel.textColor = .white.withAlphaComponent(0.86)

        followLabel.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        followLabel.textColor = .white.withAlphaComponent(0.86)
        followLabel.isUserInteractionEnabled = true
        followLabel.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(openFollow)))

        view.addSubview(avatarImageView)
        view.addSubview(nameLabel)
        view.addSubview(bioLabel)
        view.addSubview(fansLabel)
        view.addSubview(followLabel)

        avatarImageView.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.top.equalTo(view.safeAreaLayoutGuide).offset(124)
            make.width.height.equalTo(72)
        }

        nameLabel.snp.makeConstraints { make in
            make.leading.equalTo(avatarImageView.snp.trailing).offset(16)
            make.trailing.lessThanOrEqualTo(view.safeAreaLayoutGuide).offset(-20)
            make.top.equalTo(avatarImageView).offset(5)
        }

        bioLabel.snp.makeConstraints { make in
            make.leading.equalTo(nameLabel)
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-20)
            make.top.equalTo(nameLabel.snp.bottom).offset(9)
        }

        fansLabel.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.top.equalTo(avatarImageView.snp.bottom).offset(32)
        }

        followLabel.snp.makeConstraints { make in
            make.leading.equalTo(fansLabel.snp.trailing).offset(17)
            make.centerY.equalTo(fansLabel)
        }
    }

    private func setupWorksHeader() {
        worksHeaderView.axis = .horizontal
        worksHeaderView.alignment = .center
        worksHeaderView.distribution = .fillEqually
        worksHeaderView.spacing = 18

        let leftLine = dottedLine()
        let titleLabel = UILabel()
        let rightLine = dottedLine()
        titleLabel.text = "Works"
        titleLabel.font = .monospacedSystemFont(ofSize: 18, weight: .bold)
        titleLabel.textColor = .white
        titleLabel.textAlignment = .center
        
        worksHeaderView.addArrangedSubview(leftLine)
        worksHeaderView.addArrangedSubview(titleLabel)
        worksHeaderView.addArrangedSubview(rightLine)

        view.addSubview(worksHeaderView)
        worksHeaderView.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(28)
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-28)
            make.top.equalTo(followLabel.snp.bottom).offset(32)
            make.height.equalTo(28)
        }
    }

    private func setupCollectionView() {
        collectionView.backgroundColor = .clear
        collectionView.showsVerticalScrollIndicator = false
        collectionView.alwaysBounceVertical = true
        collectionView.contentInset = UIEdgeInsets(top: 4, left: 0, bottom: 22, right: 0)
        collectionView.dataSource = self
        collectionView.register(ProfileWorkCell.self, forCellWithReuseIdentifier: ProfileWorkCell.reuseIdentifier)

        view.addSubview(collectionView)
        collectionView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.top.equalTo(worksHeaderView.snp.bottom).offset(4)
            make.bottom.equalToSuperview()
        }
    }

    private func configureProfile() {
        let user = session.currentUser
        let displayName = user?.displayName.isEmpty == false ? user?.displayName ?? "" : "Zach Estes"
        let bio = user?.bio.isEmpty == false ? user?.bio ?? "" : "The wind is coming from a distant\nplace. It wouldn't hurt to take a\nlook."
        let stats = displayStats()

        nameLabel.text = displayName
        bioLabel.text = bio
        fansLabel.attributedText = statText(title: "Fans", value: stats.fans)
        followLabel.attributedText = statText(title: "Follow", value: stats.follow)
    }

    private func displayStats() -> (fans: Int, follow: Int) {
        guard let user = session.currentUser, let stats = try? userRepository.profileStats(for: user.id) else {
            return (100, 100)
        }
        return (
            stats.followerCount == 0 ? 100 : stats.followerCount,
            stats.followingCount == 0 ? 100 : stats.followingCount
        )
    }

    private func dottedLine() -> UILabel {
        let label = UILabel()
        label.text = "................"
        label.font = .monospacedSystemFont(ofSize: 10, weight: .regular)
        label.textColor = .white
        label.textAlignment = .center
        label.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return label
    }

    private func statText(title: String, value: Int) -> NSAttributedString {
        let text = "\(title):\(value)"
        let attributed = NSMutableAttributedString(
            string: text,
            attributes: [
                .font: UIFont.monospacedSystemFont(ofSize: 14, weight: .regular),
                .foregroundColor: UIColor.white.withAlphaComponent(0.86)
            ]
        )
        let valueRange = (text as NSString).range(of: "\(value)")
        attributed.addAttributes(
            [
                .font: UIFont.monospacedSystemFont(ofSize: 14, weight: .bold),
                .foregroundColor: UIColor.white
            ],
            range: valueRange
        )
        return attributed
    }

    @objc private func openSettings() {
        let controller = SettingsViewController()
        controller.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(controller, animated: true)
    }

    @objc private func openWallet() {
        let controller = MyDiamondsViewController()
        controller.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(controller, animated: true)
    }

    @objc private func openFollow() {
        let controller = FollowViewController()
        controller.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(controller, animated: true)
    }

    private static func makeWorksLayout() -> UICollectionViewLayout {
        let itemSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1),
            heightDimension: .absolute(236)
        )
        let item = NSCollectionLayoutItem(layoutSize: itemSize)
        let group = NSCollectionLayoutGroup.vertical(layoutSize: itemSize, subitems: [item])
        let section = NSCollectionLayoutSection(group: group)
        section.interGroupSpacing = 13
        section.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 20, bottom: 0, trailing: 20)
        return UICollectionViewCompositionalLayout(section: section)
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        works.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: ProfileWorkCell.reuseIdentifier,
            for: indexPath
        ) as? ProfileWorkCell else {
            return UICollectionViewCell()
        }
        cell.configure(with: works[indexPath.item])
        return cell
    }
}

@MainActor
private final class ProfileWorkCell: UICollectionViewCell {
    static let reuseIdentifier = "ProfileWorkCell"

    private let cardView = UIView()
    private let imageView = UIImageView()
    private let themeLabel = UILabel()
    private let playButton = UIImageView()
    private let floatingHeartsLabel = UILabel()
    private let likeBadgeView = UIView()
    private let likeIconView = UIImageView(image: UIImage(systemName: "heart.fill"))
    private let likeCountLabel = UILabel()
    private let descriptionLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        themeLabel.isHidden = true
        playButton.isHidden = true
    }

    func configure(with item: ProfileWorkItem) {
        imageView.backgroundColor = item.backgroundColor
        themeLabel.isHidden = !item.showsTheme
        playButton.isHidden = !item.showsPlayButton
        playButton.tintColor = item.accentColor
        descriptionLabel.text = item.title
    }

    private func setupView() {
        contentView.backgroundColor = .clear

        cardView.backgroundColor = UIColor(red: 0.09, green: 0.09, blue: 0.09, alpha: 1)
        cardView.layer.cornerRadius = 18
        cardView.layer.borderWidth = 2
        cardView.layer.borderColor = UIColor.white.withAlphaComponent(0.14).cgColor
        cardView.layer.shadowColor = UIColor.black.cgColor
        cardView.layer.shadowOpacity = 0.36
        cardView.layer.shadowOffset = CGSize(width: 0, height: 5)
        cardView.layer.shadowRadius = 10

        imageView.layer.cornerRadius = 15
        imageView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        imageView.layer.masksToBounds = true

        themeLabel.text = "# Theme"
        themeLabel.font = .monospacedSystemFont(ofSize: 10, weight: .medium)
        themeLabel.textColor = .black
        themeLabel.textAlignment = .center
        themeLabel.backgroundColor = .white
        themeLabel.layer.cornerRadius = 10
        themeLabel.layer.masksToBounds = true
        themeLabel.isHidden = true

        playButton.image = UIImage(systemName: "play.fill")
        playButton.backgroundColor = UIColor.white.withAlphaComponent(0.72)
        playButton.layer.cornerRadius = 18
        playButton.contentMode = .center
        playButton.isHidden = true

        floatingHeartsLabel.text = "♥\n♥\n♥"
        floatingHeartsLabel.font = .systemFont(ofSize: 22, weight: .bold)
        floatingHeartsLabel.textColor = UIColor(red: 1.0, green: 0.24, blue: 0.31, alpha: 0.82)
        floatingHeartsLabel.numberOfLines = 3
        floatingHeartsLabel.textAlignment = .center

        likeBadgeView.backgroundColor = .white
        likeBadgeView.layer.cornerRadius = 13
        likeBadgeView.layer.masksToBounds = true

        likeIconView.tintColor = UIColor(red: 1.0, green: 0.24, blue: 0.31, alpha: 1)
        likeIconView.contentMode = .scaleAspectFit

        likeCountLabel.text = "124"
        likeCountLabel.font = .monospacedSystemFont(ofSize: 12, weight: .medium)
        likeCountLabel.textColor = UIColor(red: 0.24, green: 0.24, blue: 0.24, alpha: 1)

        descriptionLabel.font = .monospacedSystemFont(ofSize: 12, weight: .regular)
        descriptionLabel.textColor = .white
        descriptionLabel.numberOfLines = 2

        contentView.addSubview(cardView)
        cardView.addSubview(imageView)
        cardView.addSubview(themeLabel)
        cardView.addSubview(playButton)
        cardView.addSubview(floatingHeartsLabel)
        cardView.addSubview(likeBadgeView)
        likeBadgeView.addSubview(likeIconView)
        likeBadgeView.addSubview(likeCountLabel)
        cardView.addSubview(descriptionLabel)

        cardView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        imageView.snp.makeConstraints { make in
            make.leading.top.trailing.equalToSuperview().inset(7)
            make.height.equalTo(178)
        }

        themeLabel.snp.makeConstraints { make in
            make.leading.top.equalTo(imageView).offset(8)
            make.width.equalTo(58)
            make.height.equalTo(22)
        }

        playButton.snp.makeConstraints { make in
            make.center.equalTo(imageView)
            make.width.height.equalTo(36)
        }

        floatingHeartsLabel.snp.makeConstraints { make in
            make.trailing.equalTo(imageView).offset(-15)
            make.bottom.equalTo(imageView).offset(-24)
            make.width.equalTo(28)
        }

        likeBadgeView.snp.makeConstraints { make in
            make.trailing.equalTo(imageView).offset(-9)
            make.bottom.equalTo(imageView).offset(-16)
            make.width.equalTo(55)
            make.height.equalTo(26)
        }

        likeIconView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(7)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(16)
        }

        likeCountLabel.snp.makeConstraints { make in
            make.leading.equalTo(likeIconView.snp.trailing).offset(4)
            make.centerY.equalToSuperview()
            make.trailing.lessThanOrEqualToSuperview().offset(-7)
        }

        descriptionLabel.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(10)
            make.top.equalTo(imageView.snp.bottom).offset(8)
            make.bottom.lessThanOrEqualToSuperview().offset(-8)
        }
    }
}
