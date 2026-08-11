import SnapKit
import UIKit

private struct ProfileWorkItem {
    let entryID: UUID
    let type: EntryType
    let title: String
    let imageName: String
    let theme: String
    let reactionCount: Int64
    let isReacted: Bool
}

@MainActor
final class TrilyProfileViewController: UIViewController, UICollectionViewDataSource {
    private let session: AppSession
    private let memberRepository: MemberRepository
    private let entryRepository: EntryRepository
    private let replyRepository: ReplyRepository
    private let onLogOut: () -> Void
    private let balanceStore = CreditBalanceStore()
    private let backgroundImageView = UIImageView(image: UIImage(named: "trily_page_background"))
    private let headerImageView = UIImageView()
    private let headerOverlayView = UIView()
    private let headerGradientLayer = CAGradientLayer()
    private let walletButton = UIButton(type: .custom)
    private let walletBalanceLabel = UILabel()
    private let settingsButton = UIButton(type: .custom)
    private let avatarImageView = UIImageView()
    private let nameLabel = UILabel()
    private let bioLabel = UILabel()
    private let fansLabel = UILabel()
    private let connectLabel = UILabel()
    private let worksHeaderView = UIStackView()
    private lazy var collectionView = UICollectionView(
        frame: .zero,
        collectionViewLayout: Self.makeWorksLayout()
    )
    private let emptyView = TEmptyView()
    private var entryReactionObserver: NSObjectProtocol?
    private var profileChangedObserver: NSObjectProtocol?

    private var works: [ProfileWorkItem] = []

    init(
        session: AppSession,
        memberRepository: MemberRepository,
        entryRepository: EntryRepository,
        replyRepository: ReplyRepository,
        onLogOut: @escaping () -> Void
    ) {
        self.session = session
        self.memberRepository = memberRepository
        self.entryRepository = entryRepository
        self.replyRepository = replyRepository
        self.onLogOut = onLogOut
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        loadWorks()
        setupView()
        configureProfile()
        setupEntryReactionObserver()
        setupProfileChangedObserver()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadWorks()
        collectionView.reloadData()
        updateEmptyState()
        configureProfile()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        headerGradientLayer.frame = headerOverlayView.bounds
    }

    deinit {
        if let entryReactionObserver {
            NotificationCenter.default.removeObserver(entryReactionObserver)
        }
        if let profileChangedObserver {
            NotificationCenter.default.removeObserver(profileChangedObserver)
        }
    }

    private func setupView() {
        view.backgroundColor = .white
        setupBackground()
        setupHeader()
        setupProfileInfo()
        setupWorksHeader()
        setupCollectionView()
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

    private func setupHeader() {
        headerImageView.backgroundColor = .clear
        headerImageView.contentMode = .scaleAspectFill
        headerImageView.clipsToBounds = true

        headerOverlayView.backgroundColor = .clear
        headerGradientLayer.colors = [
            UIColor.white.withAlphaComponent(0).cgColor,
            UIColor.white.cgColor
        ]
        headerGradientLayer.locations = [0.45, 1]
        headerGradientLayer.startPoint = CGPoint(x: 0.5, y: 0)
        headerGradientLayer.endPoint = CGPoint(x: 0.5, y: 1)
        headerOverlayView.layer.addSublayer(headerGradientLayer)

        walletButton.setBackgroundImage(UIImage(named: "profile_recharge_banner"), for: .normal)
        walletButton.clipsToBounds = true
        walletButton.accessibilityLabel = "Wallet"
        walletButton.addTarget(self, action: #selector(openWallet), for: .touchUpInside)
        settingsButton.setImage(
            UIImage(
                systemName: "gearshape",
                withConfiguration: UIImage.SymbolConfiguration(pointSize: 18, weight: .medium)
            ),
            for: .normal
        )
        settingsButton.tintColor = .black
        settingsButton.backgroundColor = UIColor(white: 0.92, alpha: 1)
        settingsButton.layer.cornerRadius = 25
        settingsButton.accessibilityLabel = "Setting"
        settingsButton.addTarget(self, action: #selector(openSettings), for: .touchUpInside)

        view.addSubview(headerImageView)
        headerImageView.addSubview(headerOverlayView)
        view.addSubview(walletButton)
        view.addSubview(settingsButton)

        headerImageView.snp.makeConstraints { make in
            make.top.leading.trailing.equalToSuperview()
            make.height.equalTo(164)
        }

        headerOverlayView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        settingsButton.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(7)
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-17)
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
        nameLabel.textColor = .black

        bioLabel.font = .monospacedSystemFont(ofSize: 12, weight: .regular)
        bioLabel.textColor = .black
        bioLabel.numberOfLines = 3

        fansLabel.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        fansLabel.textColor = .black
        fansLabel.isUserInteractionEnabled = true
        fansLabel.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(openFans)))

        connectLabel.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        connectLabel.textColor = .black
        connectLabel.isUserInteractionEnabled = true
        connectLabel.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(openConnect)))

        view.addSubview(avatarImageView)
        view.addSubview(nameLabel)
        view.addSubview(bioLabel)
        view.addSubview(fansLabel)
        view.addSubview(connectLabel)
        view.addSubview(walletButton)
        walletButton.addSubview(walletBalanceLabel)

        walletBalanceLabel.font = .monospacedSystemFont(ofSize: 9, weight: .medium)
        walletBalanceLabel.textColor = .white
        walletBalanceLabel.textAlignment = .center
        walletBalanceLabel.isUserInteractionEnabled = false

        avatarImageView.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.top.equalTo(view.safeAreaLayoutGuide).offset(77)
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

        connectLabel.snp.makeConstraints { make in
            make.leading.equalTo(fansLabel.snp.trailing).offset(17)
            make.centerY.equalTo(fansLabel)
        }

        walletButton.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-20)
            make.top.equalTo(fansLabel.snp.bottom).offset(16)
            make.height.equalTo(walletButton.snp.width).multipliedBy(100.0 / 330.0)
        }

        walletBalanceLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview().offset(-5)
            make.centerY.equalToSuperview().offset(32)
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
        titleLabel.textColor = .black
        titleLabel.textAlignment = .center
        
        worksHeaderView.addArrangedSubview(leftLine)
        worksHeaderView.addArrangedSubview(titleLabel)
        worksHeaderView.addArrangedSubview(rightLine)

        view.addSubview(worksHeaderView)
        worksHeaderView.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(28)
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-28)
            make.top.equalTo(walletButton.snp.bottom).offset(14)
            make.height.equalTo(28)
        }
    }

    private func setupCollectionView() {
        collectionView.backgroundColor = .clear
        collectionView.showsVerticalScrollIndicator = false
        collectionView.alwaysBounceVertical = true
        collectionView.contentInset = UIEdgeInsets(top: 14, left: 0, bottom: 108, right: 0)
        collectionView.verticalScrollIndicatorInsets = UIEdgeInsets(top: 14, left: 0, bottom: 108, right: 0)
        collectionView.contentInsetAdjustmentBehavior = .never
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(ProfileWorkCell.self, forCellWithReuseIdentifier: ProfileWorkCell.reuseIdentifier)

        view.addSubview(collectionView)
        collectionView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.top.equalTo(worksHeaderView.snp.bottom).offset(4)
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

    private func updateEmptyState() {
        let isEmpty = works.isEmpty
        emptyView.isHidden = !isEmpty
        collectionView.isHidden = isEmpty
    }

    private func loadWorks() {
        guard let memberID = session.currentMember?.id else {
            works = []
            return
        }

        let entries = (try? entryRepository.fetchEntries(authorID: memberID)) ?? []
        works = entries.map {
            ProfileWorkItem(
                entryID: $0.id,
                type: $0.type,
                title: $0.content,
                imageName: $0.imageName,
                theme: $0.theme,
                reactionCount: $0.reactionCount,
                isReacted: (try? entryRepository.isEntryReacted(entryID: $0.id, memberID: memberID)) ?? false
            )
        }
    }

    private func setupEntryReactionObserver() {
        entryReactionObserver = NotificationCenter.default.addObserver(
            forName: .trilyEntryReactionChanged,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.loadWorks()
                self?.collectionView.reloadData()
            }
        }
    }

    private func setupProfileChangedObserver() {
        profileChangedObserver = NotificationCenter.default.addObserver(
            forName: .trilyCurrentMemberProfileChanged,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.configureProfile()
                self.loadWorks()
                self.collectionView.reloadData()
                self.updateEmptyState()
            }
        }
    }

    private func openEntry(_ item: ProfileWorkItem) {
        guard let entry = try? entryRepository.fetchEntry(id: item.entryID) else { return }

        let controller: UIViewController
        switch entry.type {
        case .video:
            controller = TrilyVideoPlayerViewController(
                entryID: entry.id,
                videoURL: LocalVideoStore.localVideoURL(from: entry.imageName),
                fallbackImageName: entry.imageName,
                caption: entry.content,
                authorID: entry.authorID,
                session: session,
                memberRepository: memberRepository,
                entryRepository: entryRepository,
                replyRepository: replyRepository,
                onLogOut: onLogOut
            )
        case .dynamic:
            controller = TrilyJourneyDetailViewController(
                entryID: entry.id,
                session: session,
                memberRepository: memberRepository,
                entryRepository: entryRepository,
                replyRepository: replyRepository,
                onLogIn: onLogOut
            )
        }
        controller.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(controller, animated: true)
    }

    private func configureProfile() {
        let member = session.currentMember
        let displayName = member?.displayName.isEmpty == false ? member?.displayName ?? "" : "Zach Estes"
        let bio = member?.bio.isEmpty == false ? member?.bio ?? "" : "The wind is coming from a distant\nplace. It wouldn't hurt to take a\nlook."
        let stats = displayStats()

        headerImageView.image = profileAvatarImage()
        avatarImageView.image = profileAvatarImage()
        avatarImageView.contentMode = .scaleAspectFill
        nameLabel.text = displayName
        bioLabel.text = bio
        fansLabel.attributedText = statText(title: "Fans", value: stats.fans)
        connectLabel.attributedText = statText(title: "Follow", value: stats.connect)
        refreshWalletBalance()
    }

    private func refreshWalletBalance() {
        guard let memberID = session.currentMember?.id ?? session.persistedMemberID else {
            walletBalanceLabel.text = "My Balance: 0"
            return
        }
        let balance = (try? balanceStore.balance(for: memberID)) ?? 0
        walletBalanceLabel.text = "My Balance: \(balance)"
    }

    private func profileAvatarImage() -> UIImage? {
        guard let avatarName = session.currentMember?.avatarName else {
            return UIImage(named: "home_avatar")
        }
        return UIImage(named: avatarName)
            ?? LocalImageStore.image(from: avatarName)
            ?? UIImage(named: "home_avatar")
    }

    private func displayStats() -> (fans: Int, connect: Int) {
        guard let member = session.currentMember, let stats = try? memberRepository.profileStats(for: member.id) else {
            return (0, 0)
        }
        return (stats.connectorCount, stats.connectedCount)
    }

    private func dottedLine() -> UILabel {
        let label = UILabel()
        label.text = "................"
        label.font = .monospacedSystemFont(ofSize: 10, weight: .regular)
        label.textColor = .black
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
                .foregroundColor: UIColor.black
            ]
        )
        let valueRange = (text as NSString).range(of: "\(value)")
        attributed.addAttributes(
            [
                .font: UIFont.monospacedSystemFont(ofSize: 14, weight: .bold),
                .foregroundColor: UIColor.black
            ],
            range: valueRange
        )
        return attributed
    }

    @objc private func openSettings() {
        let controller = TrilySettingsViewController(
            session: session,
            memberRepository: memberRepository,
            onLogOut: onLogOut
        )
        controller.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(controller, animated: true)
    }

    @objc private func openWallet() {
        guard session.currentMember?.isGuest != true else {
            presentLogInPrompt()
            return
        }

        let controller = TrilyWalletViewController(session: session)
        controller.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(controller, animated: true)
    }

    private func presentLogInPrompt() {
        let controller = TrilyAuthenticationPromptViewController()
        controller.onLogIn = { [weak self] in
            self?.onLogOut()
        }
        controller.modalPresentationStyle = .overFullScreen
        controller.modalTransitionStyle = .crossDissolve
        present(controller, animated: true)
    }

    @objc private func openConnect() {
        let controller = TrilyFollowingViewController(
            session: session,
            memberRepository: memberRepository,
            entryRepository: entryRepository,
            replyRepository: replyRepository,
            onLogOut: onLogOut
        )
        controller.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(controller, animated: true)
    }

    @objc private func openFans() {
        let controller = TrilyFollowersViewController(
            session: session,
            memberRepository: memberRepository,
            entryRepository: entryRepository,
            replyRepository: replyRepository,
            onLogOut: onLogOut
        )
        controller.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(controller, animated: true)
    }

    private static func makeWorksLayout() -> UICollectionViewLayout {
        let itemSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1),
            heightDimension: .absolute(239)
        )
        let item = NSCollectionLayoutItem(layoutSize: itemSize)
        let group = NSCollectionLayoutGroup.vertical(layoutSize: itemSize, subitems: [item])
        let section = NSCollectionLayoutSection(group: group)
        section.interGroupSpacing = 12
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

extension TrilyProfileViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard works.indices.contains(indexPath.item) else { return }
        collectionView.deselectItem(at: indexPath, animated: true)
        openEntry(works[indexPath.item])
    }
}

@MainActor
private final class ProfileWorkCell: UICollectionViewCell {
    static let reuseIdentifier = "ProfileWorkCell"

    private let cardView = UIView()
    private let imageView = UIImageView()
    private let themeContainerView = UIView()
    private let themeLabel = UILabel()
    private let playButton = UIImageView()
    private let reactionBadgeView = UIView()
    private let reactionContentStackView = UIStackView()
    private let reactionIconView = UIImageView(image: UIImage(named: "reaction_un"))
    private let reactionCountLabel = UILabel()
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
        themeLabel.text = nil
        themeContainerView.isHidden = true
        playButton.isHidden = true
    }

    func configure(with item: ProfileWorkItem) {
        imageView.image = nil
        if let videoURL = LocalVideoStore.localVideoURL(from: item.imageName) {
            imageView.image = VideoThumbnailGenerator.thumbnail(from: videoURL)
        } else if let localImage = LocalImageStore.image(from: item.imageName) {
            imageView.image = localImage
        } else {
            imageView.image = UIImage(named: item.imageName)
        }
        themeLabel.text = "# \(item.theme)"
        themeContainerView.isHidden = item.theme.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        playButton.isHidden = item.type != .video
        playButton.tintColor = UIColor(red: 0.91, green: 0.94, blue: 0.42, alpha: 1)
        reactionCountLabel.text = "\(item.reactionCount)"
        reactionIconView.image = UIImage(named: item.isReacted ? "reaction" : "reaction_un")?.withRenderingMode(.alwaysOriginal)
        descriptionLabel.text = item.title
    }

    private func setupView() {
        contentView.backgroundColor = .clear

        cardView.backgroundColor = UIColor(red: 0.99, green: 1.00, blue: 0.94, alpha: 1)
        cardView.layer.cornerRadius = 18
        cardView.layer.borderWidth = 1
        cardView.layer.borderColor = UIColor(red: 0.90, green: 0.96, blue: 0.35, alpha: 1).cgColor

        imageView.layer.cornerRadius = 15
        imageView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        imageView.layer.masksToBounds = true
        imageView.contentMode = .scaleAspectFill
        imageView.backgroundColor = UIColor(red: 0.20, green: 0.23, blue: 0.18, alpha: 1)

        themeContainerView.backgroundColor = .white
        themeContainerView.layer.cornerRadius = 11
        themeContainerView.layer.masksToBounds = true
        themeContainerView.isHidden = true

        themeLabel.font = .monospacedSystemFont(ofSize: 10, weight: .medium)
        themeLabel.textColor = .black
        themeLabel.textAlignment = .center
        themeLabel.numberOfLines = 1
        themeLabel.lineBreakMode = .byTruncatingTail

        playButton.image = UIImage(systemName: "play.fill")
        playButton.backgroundColor = UIColor.white.withAlphaComponent(0.72)
        playButton.layer.cornerRadius = 18
        playButton.contentMode = .center
        playButton.isHidden = true

        reactionBadgeView.backgroundColor = .white
        reactionBadgeView.layer.cornerRadius = 13
        reactionBadgeView.layer.masksToBounds = true

        reactionIconView.contentMode = .scaleAspectFit

        reactionContentStackView.axis = .horizontal
        reactionContentStackView.alignment = .center
        reactionContentStackView.spacing = 4

        reactionCountLabel.text = "124"
        reactionCountLabel.font = .monospacedSystemFont(ofSize: 12, weight: .medium)
        reactionCountLabel.textColor = UIColor(red: 0.24, green: 0.24, blue: 0.24, alpha: 1)
        reactionCountLabel.setContentCompressionResistancePriority(.required, for: .horizontal)

        descriptionLabel.font = .monospacedSystemFont(ofSize: 12, weight: .regular)
        descriptionLabel.textColor = .black
        descriptionLabel.numberOfLines = 2

        contentView.addSubview(cardView)
        cardView.addSubview(imageView)
        cardView.addSubview(themeContainerView)
        themeContainerView.addSubview(themeLabel)
        cardView.addSubview(playButton)
        cardView.addSubview(reactionBadgeView)
        reactionBadgeView.addSubview(reactionContentStackView)
        reactionContentStackView.addArrangedSubview(reactionIconView)
        reactionContentStackView.addArrangedSubview(reactionCountLabel)
        cardView.addSubview(descriptionLabel)

        cardView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        imageView.snp.makeConstraints { make in
            make.leading.top.trailing.equalToSuperview().inset(7)
            make.height.equalTo(178)
        }

        themeContainerView.snp.makeConstraints { make in
            make.leading.top.equalTo(imageView).offset(8)
            make.height.equalTo(22)
            make.trailing.lessThanOrEqualTo(imageView).offset(-8)
        }

        themeLabel.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(12)
            make.centerY.equalToSuperview()
        }

        playButton.snp.makeConstraints { make in
            make.center.equalTo(imageView)
            make.width.height.equalTo(36)
        }

        reactionBadgeView.snp.makeConstraints { make in
            make.trailing.equalTo(imageView).offset(-9)
            make.bottom.equalTo(imageView).offset(-16)
            make.width.greaterThanOrEqualTo(55)
            make.height.equalTo(26)
        }

        reactionContentStackView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.leading.greaterThanOrEqualToSuperview().offset(7)
            make.trailing.lessThanOrEqualToSuperview().offset(-7)
        }

        reactionIconView.snp.makeConstraints { make in
            make.width.height.equalTo(16)
        }

        descriptionLabel.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(10)
            make.top.equalTo(imageView.snp.bottom).offset(8)
            make.bottom.lessThanOrEqualToSuperview().offset(-8)
        }
    }
}
