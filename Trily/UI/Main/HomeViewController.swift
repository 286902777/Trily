import SnapKit
import UIKit

@MainActor
final class HomeViewController: UIViewController {
    private let session: AppSession
    private let memberRepository: MemberRepository
    private let entryRepository: EntryRepository
    private let replyRepository: ReplyRepository
    private let onLogOut: () -> Void
    private let backgroundImageView = UIImageView(image: UIImage(named: "c_bg"))
    private let avatarImageView = UIImageView(image: UIImage(named: "home_avatar"))
    private let nameLabel = UILabel()
    private let welcomeLabel = UILabel()
    private let aiCardView = UIView()
    private let aiBackgroundImageView = UIImageView(image: UIImage(named: "conversation_bg"))
    private let aiPersonImageView = UIImageView(image: UIImage(named: "pople_bg"))
    private let aiTitleLabel = UILabel()
    private let aiBodyLabel = UILabel()
    private let beginButton = UIButton(type: .custom)
    private let sectionTitleLabel = UILabel()
    private let addButton = UIButton(type: .custom)
    private lazy var collectionView = UICollectionView(frame: .zero, collectionViewLayout: makeSuggestionsLayout())
    private let emptyView = TEmptyView()
    private var dataSource: UICollectionViewDiffableDataSource<Int, HomeSuggestion>?
    private var entryCreatedObserver: NSObjectProtocol?
    private var restrictionListObserver: NSObjectProtocol?
    private var profileChangedObserver: NSObjectProtocol?

    private var suggestions: [HomeSuggestion] = []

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
        setupView()
        setupEntryCreatedObserver()
        setupRestrictionListObserver()
        setupProfileChangedObserver()
        refreshSuggestions(animatingDifferences: false)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        nameLabel.text = displayName()
        avatarImageView.image = currentMemberAvatarImage()
        refreshSuggestions(animatingDifferences: false)
    }

    deinit {
        if let entryCreatedObserver {
            NotificationCenter.default.removeObserver(entryCreatedObserver)
        }
        if let restrictionListObserver {
            NotificationCenter.default.removeObserver(restrictionListObserver)
        }
        if let profileChangedObserver {
            NotificationCenter.default.removeObserver(profileChangedObserver)
        }
    }

    private func setupView() {
        view.backgroundColor = .black
        setupBackground()
        setupProfileHeader()
        setupAICard()
        setupSuggestionHeader()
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

    private func setupProfileHeader() {
        avatarImageView.image = currentMemberAvatarImage()
        avatarImageView.contentMode = .scaleAspectFill
        avatarImageView.clipsToBounds = true
        avatarImageView.layer.cornerRadius = 29

        nameLabel.text = displayName()
        nameLabel.font = .monospacedSystemFont(ofSize: 18, weight: .bold)
        nameLabel.textColor = .white
        nameLabel.numberOfLines = 1

        welcomeLabel.text = "Welcome! Let's explore the world\ntogether."
        welcomeLabel.font = .monospacedSystemFont(ofSize: 12, weight: .regular)
        welcomeLabel.textColor = .white
        welcomeLabel.numberOfLines = 2

        let textStack = UIStackView(arrangedSubviews: [nameLabel, welcomeLabel])
        textStack.axis = .vertical
        textStack.spacing = 6
        textStack.alignment = .leading

        view.addSubview(avatarImageView)
        view.addSubview(textStack)

        avatarImageView.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.top.equalTo(view.safeAreaLayoutGuide).offset(22)
            make.width.height.equalTo(58)
        }

        textStack.snp.makeConstraints { make in
            make.leading.equalTo(avatarImageView.snp.trailing).offset(22)
            make.centerY.equalTo(avatarImageView)
            make.trailing.lessThanOrEqualTo(view.safeAreaLayoutGuide).offset(-20)
        }
    }

    private func setupAICard() {
        aiCardView.clipsToBounds = true
        aiCardView.layer.cornerRadius = 18

        aiBackgroundImageView.contentMode = .scaleAspectFill
        aiBackgroundImageView.clipsToBounds = true

        aiPersonImageView.contentMode = .scaleAspectFit
        aiPersonImageView.clipsToBounds = false

        aiTitleLabel.text = "Trily AI"
        aiTitleLabel.font = .monospacedSystemFont(ofSize: 20, weight: .bold)
        aiTitleLabel.textColor = .black

        aiBodyLabel.text = "Hello! I will be here to assist you in\nsolving any problems and ensure you\nhave a perfect journey."
        aiBodyLabel.font = .monospacedSystemFont(ofSize: 10, weight: .regular)
        aiBodyLabel.textColor = .black
        aiBodyLabel.numberOfLines = 3

        beginButton.setTitle("Let's begin.", for: .normal)
        beginButton.setTitleColor(.white, for: .normal)
        beginButton.titleLabel?.font = .monospacedSystemFont(ofSize: 10, weight: .bold)
        beginButton.backgroundColor = .black
        beginButton.layer.cornerRadius = 14
        beginButton.contentEdgeInsets = UIEdgeInsets(top: 0, left: 12, bottom: 0, right: 12)
        beginButton.addTarget(self, action: #selector(openInterestAI), for: .touchUpInside)

        view.addSubview(aiCardView)
        aiCardView.addSubview(aiBackgroundImageView)
        aiCardView.addSubview(aiPersonImageView)
        aiCardView.addSubview(aiTitleLabel)
        aiCardView.addSubview(aiBodyLabel)
        aiCardView.addSubview(beginButton)

        aiCardView.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-20)
            make.top.equalTo(avatarImageView.snp.bottom).offset(28)
            make.height.equalTo(121)
        }

        aiBackgroundImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        aiPersonImageView.snp.makeConstraints { make in
            make.top.trailing.equalToSuperview()
            make.bottom.equalToSuperview().offset(16)
            make.width.equalTo(aiCardView.snp.width).multipliedBy(0.34)
        }

        aiTitleLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(13)
            make.top.equalToSuperview().offset(14)
        }

        aiBodyLabel.snp.makeConstraints { make in
            make.leading.equalTo(aiTitleLabel)
            make.top.equalTo(aiTitleLabel.snp.bottom).offset(8)
            make.trailing.lessThanOrEqualTo(aiPersonImageView.snp.leading).offset(-4)
        }

        beginButton.snp.makeConstraints { make in
            make.leading.equalTo(aiTitleLabel)
            make.top.equalTo(aiBodyLabel.snp.bottom).offset(6)
            make.height.equalTo(28)
        }
    }

    private func setupSuggestionHeader() {
        sectionTitleLabel.text = "You might like"
        sectionTitleLabel.font = .monospacedSystemFont(ofSize: 18, weight: .bold)
        sectionTitleLabel.textColor = .white

        let plusImage = UIImage(systemName: "plus", withConfiguration: UIImage.SymbolConfiguration(pointSize: 18, weight: .heavy))
        addButton.setImage(plusImage, for: .normal)
        addButton.tintColor = .white
        addButton.backgroundColor = UIColor.white.withAlphaComponent(0.18)
        addButton.layer.cornerRadius = 14
        addButton.layer.borderWidth = 2
        addButton.layer.borderColor = UIColor.white.withAlphaComponent(0.18).cgColor
        addButton.addTarget(self, action: #selector(openReleaseImage), for: .touchUpInside)

        view.addSubview(sectionTitleLabel)
        view.addSubview(addButton)

        sectionTitleLabel.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.top.equalTo(aiCardView.snp.bottom).offset(24)
            make.trailing.lessThanOrEqualTo(addButton.snp.leading).offset(-12)
        }

        addButton.snp.makeConstraints { make in
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-20)
            make.centerY.equalTo(sectionTitleLabel)
            make.width.equalTo(66)
            make.height.equalTo(28)
        }
    }

    private func setupCollectionView() {
        collectionView.backgroundColor = .clear
        collectionView.showsVerticalScrollIndicator = false
        collectionView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 108, right: 0)
        collectionView.verticalScrollIndicatorInsets = UIEdgeInsets(top: 0, left: 0, bottom: 108, right: 0)
        collectionView.contentInsetAdjustmentBehavior = .never
        collectionView.delegate = self
        collectionView.register(HomeSuggestionCell.self, forCellWithReuseIdentifier: HomeSuggestionCell.reuseIdentifier)

        dataSource = UICollectionViewDiffableDataSource<Int, HomeSuggestion>(
            collectionView: collectionView
        ) { collectionView, indexPath, suggestion in
            guard let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: HomeSuggestionCell.reuseIdentifier,
                for: indexPath
            ) as? HomeSuggestionCell else {
                return UICollectionViewCell()
            }
            cell.configure(with: suggestion)
            return cell
        }

        view.addSubview(collectionView)
        collectionView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.top.equalTo(sectionTitleLabel.snp.bottom).offset(17)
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

    private func applySuggestions(animatingDifferences: Bool) {
        var snapshot = NSDiffableDataSourceSnapshot<Int, HomeSuggestion>()
        snapshot.appendSections([0])
        snapshot.appendItems(suggestions)
        dataSource?.apply(snapshot, animatingDifferences: animatingDifferences)
        updateEmptyState()
    }

    private func updateEmptyState() {
        let isEmpty = suggestions.isEmpty
        emptyView.isHidden = !isEmpty
        collectionView.isHidden = isEmpty
    }

    private func reloadSuggestions() {
        guard let currentMemberID = session.currentMember?.id else {
            suggestions = []
            return
        }

        let entries = (try? entryRepository.fetchHomeEntries(currentMemberID: currentMemberID)) ?? []
        suggestions = entries.map {
            HomeSuggestion(
                id: $0.id,
                authorID: $0.authorID,
                imageName: $0.imageName,
                theme: $0.theme,
                caption: $0.content
            )
        }
    }

    private func refreshAfterEntryCreated() {
        refreshSuggestions(animatingDifferences: true)
    }

    private func refreshSuggestions(animatingDifferences: Bool) {
        reloadSuggestions()
        applySuggestions(animatingDifferences: animatingDifferences)
    }

    private func setupEntryCreatedObserver() {
        entryCreatedObserver = NotificationCenter.default.addObserver(
            forName: .trilyEntryCreated,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            Task { @MainActor [weak self] in
                if let entry = notification.object as? EntryRecord, entry.type != .dynamic {
                    return
                }
                self?.refreshSuggestions(animatingDifferences: true)
            }
        }
    }

    private func setupRestrictionListObserver() {
        restrictionListObserver = NotificationCenter.default.addObserver(
            forName: .trilyRestrictionListChanged,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.refreshSuggestions(animatingDifferences: true)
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
                self.nameLabel.text = self.displayName()
                self.avatarImageView.image = self.currentMemberAvatarImage()
                self.refreshSuggestions(animatingDifferences: false)
            }
        }
    }

    private func makeSuggestionsLayout() -> UICollectionViewLayout {
        UICollectionViewCompositionalLayout { _, environment in
            let horizontalInset: CGFloat = 20
            let columnSpacing: CGFloat = 20
            let availableWidth = environment.container.effectiveContentSize.width - horizontalInset * 2
            let itemWidth = floor((availableWidth - columnSpacing) / 2)
            let imageWidth = max(0, itemWidth - 16)
            let imageHeight = imageWidth * 180 / 140
            let estimatedItemHeight = 8 + imageHeight + 9 + 36 + 8

            let itemSize = NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1),
                heightDimension: .estimated(estimatedItemHeight)
            )
            let item = NSCollectionLayoutItem(layoutSize: itemSize)
            let groupSize = NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1),
                heightDimension: .estimated(estimatedItemHeight)
            )
            let group = NSCollectionLayoutGroup.horizontal(layoutSize: groupSize, subitem: item, count: 2)
            group.interItemSpacing = .fixed(columnSpacing)

            let section = NSCollectionLayoutSection(group: group)
            section.interGroupSpacing = 15
            section.contentInsets = NSDirectionalEdgeInsets(
                top: 0,
                leading: horizontalInset,
                bottom: 24,
                trailing: horizontalInset
            )
            return section
        }
    }

    private func displayName() -> String {
        guard let name = session.currentMember?.displayName.trimmingCharacters(in: .whitespacesAndNewlines), !name.isEmpty else {
            return "Zach Estes"
        }
        return name
    }

    private func currentMemberAvatarImage() -> UIImage? {
        guard let avatarName = session.currentMember?.avatarName, !avatarName.isEmpty else {
            return UIImage(named: "home_avatar")
        }
        return UIImage(named: avatarName)
            ?? LocalImageStore.image(from: avatarName)
            ?? UIImage(named: "home_avatar")
    }

    @objc private func openReleaseImage() {
        let controller = ReleaseImageViewController(
            session: session,
            entryRepository: entryRepository,
            onEntryCreated: { [weak self] in
                self?.refreshAfterEntryCreated()
            }
        )
        navigationController?.pushViewController(controller, animated: true)
    }

    @objc private func openInterestAI() {
        let controller = InterestAIViewController(session: session, onLogOut: onLogOut)
        controller.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(controller, animated: true)
    }

    private func openDynamicDetail(at indexPath: IndexPath, suggestion: HomeSuggestion) {
        let controller = DynamicDetailViewController(
            entryID: suggestion.id,
            session: session,
            memberRepository: memberRepository,
            entryRepository: entryRepository,
            replyRepository: replyRepository
        )
        controller.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(controller, animated: true)
    }

    private func authorName(for authorID: UUID) -> String {
        guard let object = try? memberRepository.member(id: authorID) else {
            return "Apien"
        }
        return memberRepository.record(from: object).displayName
    }
}

extension HomeViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let suggestion = dataSource?.itemIdentifier(for: indexPath) else { return }
        collectionView.deselectItem(at: indexPath, animated: true)
        openDynamicDetail(at: indexPath, suggestion: suggestion)
    }
}

nonisolated private struct HomeSuggestion: Hashable, Sendable {
    let id: UUID
    let authorID: UUID
    let imageName: String
    let theme: String
    let caption: String
}

private final class HomeSuggestionCell: UICollectionViewCell {
    static let reuseIdentifier = "HomeSuggestionCell"

    private let imageView = UIImageView()
    private let themeContainerView = UIView()
    private let themeLabel = UILabel()
    private let captionLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        imageView.image = nil
        themeLabel.text = nil
        captionLabel.text = nil
    }

    func configure(with suggestion: HomeSuggestion) {
        if let videoURL = LocalVideoStore.localVideoURL(from: suggestion.imageName) {
            imageView.image = VideoThumbnailGenerator.thumbnail(from: videoURL)
        } else if let localImage = LocalImageStore.image(from: suggestion.imageName) {
            imageView.image = localImage
        } else {
            imageView.image = UIImage(named: suggestion.imageName) ?? UIImage(named: "home_reaction_park")
        }
        themeLabel.text = "# \(suggestion.theme)"
        captionLabel.text = suggestion.caption
    }

    private func setupView() {
        contentView.backgroundColor = UIColor.white.withAlphaComponent(0.12)
        contentView.layer.cornerRadius = 16
        contentView.layer.masksToBounds = true
        contentView.layer.borderWidth = 1
        contentView.layer.borderColor = UIColor.white.withAlphaComponent(0.10).cgColor

        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 12

        themeContainerView.backgroundColor = .white
        themeContainerView.layer.cornerRadius = 11
        themeContainerView.layer.masksToBounds = true

        themeLabel.text = "# Theme"
        themeLabel.font = .monospacedSystemFont(ofSize: 10, weight: .regular)
        themeLabel.textColor = .black
        themeLabel.textAlignment = .center
        themeLabel.numberOfLines = 1
        themeLabel.setContentCompressionResistancePriority(.required, for: .horizontal)

        captionLabel.font = .monospacedSystemFont(ofSize: 10, weight: .regular)
        captionLabel.textColor = .white
        captionLabel.numberOfLines = 2
        captionLabel.lineBreakMode = .byTruncatingTail
        captionLabel.setContentCompressionResistancePriority(.required, for: .vertical)
        captionLabel.setContentHuggingPriority(.required, for: .vertical)

        contentView.addSubview(imageView)
        contentView.addSubview(themeContainerView)
        themeContainerView.addSubview(themeLabel)
        contentView.addSubview(captionLabel)

        imageView.snp.makeConstraints { make in
            make.leading.trailing.top.equalToSuperview().inset(8)
            make.height.equalTo(imageView.snp.width).multipliedBy(180.0 / 140.0)
        }

        themeContainerView.snp.makeConstraints { make in
            make.leading.top.equalToSuperview().offset(16)
            make.height.equalTo(22)
        }

        themeLabel.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(12)
            make.centerY.equalToSuperview()
        }

        captionLabel.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(8)
            make.top.equalTo(imageView.snp.bottom).offset(9)
            make.bottom.equalToSuperview().offset(-8)
        }
    }
}
