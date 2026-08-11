import SnapKit
import UIKit

@MainActor
final class TrilyVideoFeedViewController: UIViewController, UICollectionViewDataSource {
    private let session: AppSession
    private let memberRepository: MemberRepository
    private let entryRepository: EntryRepository
    private let replyRepository: ReplyRepository
    private let onLogOut: () -> Void
    private let backgroundImageView = UIImageView(image: UIImage(named: "trily_page_background"))
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let addButton = UIButton(type: .custom)
    private let emptyView = TEmptyView()
    private lazy var collectionView = UICollectionView(
        frame: .zero,
        collectionViewLayout: Self.makeLayout()
    )
    private var entries: [EntryRecord] = []
    private var entryCreatedObserver: NSObjectProtocol?
    private var entryReactionObserver: NSObjectProtocol?
    private var restrictionListObserver: NSObjectProtocol?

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
        loadEntries()
        setupView()
        setupEntryCreatedObserver()
        setupEntryReactionObserver()
        setupRestrictionListObserver()
        updateEmptyState()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refreshEntries()
    }

    deinit {
        if let entryCreatedObserver {
            NotificationCenter.default.removeObserver(entryCreatedObserver)
        }
        if let entryReactionObserver {
            NotificationCenter.default.removeObserver(entryReactionObserver)
        }
        if let restrictionListObserver {
            NotificationCenter.default.removeObserver(restrictionListObserver)
        }
    }

    private func setupView() {
        view.backgroundColor = .white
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
        titleLabel.text = "Video"
        titleLabel.font = .monospacedSystemFont(ofSize: 19, weight: .bold)
        titleLabel.textColor = .black

        subtitleLabel.text = "Discover more wonderful\nvideos"
        subtitleLabel.font = .monospacedSystemFont(ofSize: 13, weight: .regular)
        subtitleLabel.textColor = .black
        subtitleLabel.numberOfLines = 2

        let headerStack = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel])
        headerStack.axis = .vertical
        headerStack.alignment = .leading
        headerStack.spacing = 8

        let plusImage = UIImage(systemName: "plus", withConfiguration: UIImage.SymbolConfiguration(pointSize: 18, weight: .bold))
        addButton.setImage(plusImage, for: .normal)
        addButton.tintColor = .black
        addButton.backgroundColor = UIColor(
            red: 239.0 / 255.0,
            green: 239.0 / 255.0,
            blue: 239.0 / 255.0,
            alpha: 1
        )
        addButton.layer.cornerRadius = 26
        addButton.addTarget(self, action: #selector(openReleaseVideo), for: .touchUpInside)

        view.addSubview(headerStack)
        view.addSubview(addButton)

        headerStack.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.top.equalTo(view.safeAreaLayoutGuide).offset(14)
            make.trailing.lessThanOrEqualTo(addButton.snp.leading).offset(-18)
        }

        addButton.snp.makeConstraints { make in
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-20)
            make.centerY.equalTo(headerStack)
            make.width.height.equalTo(52)
        }
    }

    private func setupCollectionView() {
        collectionView.backgroundColor = .clear
        collectionView.alwaysBounceVertical = true
        collectionView.showsVerticalScrollIndicator = false
        collectionView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 108, right: 0)
        collectionView.verticalScrollIndicatorInsets = UIEdgeInsets(top: 0, left: 0, bottom: 108, right: 0)
        collectionView.contentInsetAdjustmentBehavior = .never
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(VideoFeedCell.self, forCellWithReuseIdentifier: VideoFeedCell.reuseIdentifier)

        view.addSubview(collectionView)
        collectionView.snp.makeConstraints { make in
            make.leading.trailing.bottom.equalToSuperview()
            make.top.equalTo(subtitleLabel.snp.bottom).offset(22)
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

    private func loadEntries() {
        guard let currentMemberID = session.currentMember?.id else {
            entries = []
            return
        }
        entries = (try? entryRepository.fetchFeedDynamics(currentMemberID: currentMemberID)) ?? []
    }

    private func setupEntryCreatedObserver() {
        entryCreatedObserver = NotificationCenter.default.addObserver(
            forName: .trilyEntryCreated,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            Task { @MainActor [weak self] in
                if let entry = notification.object as? EntryRecord, entry.type != .video {
                    return
                }
                self?.refreshEntries()
            }
        }
    }

    private func setupEntryReactionObserver() {
        entryReactionObserver = NotificationCenter.default.addObserver(
            forName: .trilyEntryReactionChanged,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.refreshEntries()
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
                self?.refreshEntries()
            }
        }
    }

    private func refreshEntries() {
        loadEntries()
        collectionView.reloadData()
        updateEmptyState()
    }

    private static func makeLayout() -> UICollectionViewLayout {
        let itemSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1),
            heightDimension: .fractionalHeight(1)
        )
        let item = NSCollectionLayoutItem(layoutSize: itemSize)

        let groupSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1),
            heightDimension: .absolute(240)
        )
        let group = NSCollectionLayoutGroup.vertical(layoutSize: groupSize, subitems: [item])

        let section = NSCollectionLayoutSection(group: group)
        section.interGroupSpacing = 16
        section.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 20, bottom: 24, trailing: 20)
        return UICollectionViewCompositionalLayout(section: section)
    }

    private func updateEmptyState() {
        emptyView.isHidden = !entries.isEmpty
        collectionView.isHidden = entries.isEmpty
    }

    @objc private func openReleaseVideo() {
        let controller = TrilyVideoComposerViewController(
            session: session,
            entryRepository: entryRepository,
            onEntryCreated: { [weak self] in
                self?.refreshEntries()
            }
        )
        navigationController?.pushViewController(controller, animated: true)
    }

    private func openVideoPlayer(for entry: EntryRecord) {
        let controller = TrilyVideoPlayerViewController(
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
        controller.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(controller, animated: true)
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        entries.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: VideoFeedCell.reuseIdentifier,
            for: indexPath
        ) as? VideoFeedCell else {
            return UICollectionViewCell()
        }

        let entry = entries[indexPath.item]
        let isReacted: Bool
        if let currentMemberID = session.currentMember?.id {
            isReacted = (try? entryRepository.isEntryReacted(entryID: entry.id, memberID: currentMemberID)) ?? false
        } else {
            isReacted = false
        }
        cell.configure(
            with: entry,
            isReacted: isReacted,
            isOwnEntry: entry.authorID == session.currentMember?.id,
            onReactionTapped: { [weak self] in
                self?.toggleReaction(for: entry)
            },
            onPlayTapped: { [weak self] in
                self?.openVideoPlayer(for: entry)
            },
            onMoreTapped: { [weak self] in
                self?.presentReportAction(targetMemberID: entry.authorID)
            }
        )
        return cell
    }

    private func toggleReaction(for entry: EntryRecord) {
        guard GuestAccessGuard.allow(
            session: session,
            presenting: self,
            onLogIn: onLogOut
        ) else { return }

        guard let memberID = session.currentMember?.id else {
            ToastManager.shared.show(note: "Please log in first.", in: self.view)
            return
        }

        do {
            let state = try entryRepository.toggleEntryReaction(entryID: entry.id, memberID: memberID)
            NotificationCenter.default.post(name: .trilyEntryReactionChanged, object: state)
        } catch {
            ToastManager.shared.show(note: "Unable to update the reaction right now.", in: self.view)
        }
    }

    private func presentReportAction(targetMemberID: UUID) {
        guard GuestAccessGuard.allow(
            session: session,
            presenting: self,
            onLogIn: onLogOut
        ) else { return }

        let controller = TrilyModerationActionsViewController(
            currentMemberID: session.currentMember?.id,
            targetMemberID: targetMemberID,
            memberRepository: memberRepository
        )
        controller.modalPresentationStyle = .overFullScreen
        controller.modalTransitionStyle = .crossDissolve
        present(controller, animated: true)
    }
}

extension TrilyVideoFeedViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard entries.indices.contains(indexPath.item) else { return }
        collectionView.deselectItem(at: indexPath, animated: true)
        openVideoPlayer(for: entries[indexPath.item])
    }
}

@MainActor
private final class VideoFeedCell: UICollectionViewCell {
    static let reuseIdentifier = "VideoFeedCell"

    private static let fallbackCoverColor = UIColor(red: 0.20, green: 0.23, blue: 0.18, alpha: 1)

    private let cardView = UIView()
    private let coverView = UIView()
    private let coverImageView = UIImageView()
    private let tagLabel = UILabel()
    private let moreButton = UIButton(type: .custom)
    private let playButton = UIButton(type: .custom)
    private let reactionBadgeView = UIView()
    private let reactionContentStackView = UIStackView()
    private let reactionButton = UIButton(type: .custom)
    private let reactionCountLabel = UILabel()
    private let captionLabel = UILabel()
    private var onPlayTapped: (() -> Void)?
    private var onMoreTapped: (() -> Void)?
    private var onReactionTapped: (() -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        coverImageView.image = nil
        coverImageView.isHidden = true
        tagLabel.text = nil
        captionLabel.text = nil
        reactionCountLabel.text = nil
        onPlayTapped = nil
        onMoreTapped = nil
        onReactionTapped = nil
    }

    func configure(
        with entry: EntryRecord,
        isReacted: Bool,
        isOwnEntry: Bool,
        onReactionTapped: @escaping () -> Void,
        onPlayTapped: @escaping () -> Void,
        onMoreTapped: @escaping () -> Void
    ) {
        let coverImage: UIImage?
        if let videoURL = LocalVideoStore.localVideoURL(from: entry.imageName) {
            coverImage = VideoThumbnailGenerator.thumbnail(from: videoURL)
        } else if let localImage = LocalImageStore.image(from: entry.imageName) {
            coverImage = localImage
        } else {
            coverImage = UIImage(named: entry.imageName)
        }
        coverImageView.image = coverImage
        coverImageView.isHidden = coverImage == nil
        let theme = entry.theme.trimmingCharacters(in: .whitespacesAndNewlines)
        tagLabel.text = "# \(theme.isEmpty ? "Theme" : theme)"
        captionLabel.text = entry.content
        reactionCountLabel.text = "\(entry.reactionCount)"
        reactionButton.setImage(
            UIImage(named: isReacted ? "reaction" : "reaction_un")?.withRenderingMode(.alwaysOriginal),
            for: .normal
        )
        moreButton.isHidden = isOwnEntry
        self.onReactionTapped = onReactionTapped
        self.onPlayTapped = onPlayTapped
        self.onMoreTapped = onMoreTapped
    }

    private func setupView() {
        contentView.backgroundColor = .clear

        cardView.backgroundColor = UIColor(
            red: 253.0 / 255.0,
            green: 254.0 / 255.0,
            blue: 240.0 / 255.0,
            alpha: 1
        )
        cardView.layer.cornerRadius = 18
        cardView.layer.borderWidth = 1
        cardView.layer.borderColor = UIColor(
            red: 231.0 / 255.0,
            green: 244.0 / 255.0,
            blue: 128.0 / 255.0,
            alpha: 1
        ).cgColor

        coverView.backgroundColor = Self.fallbackCoverColor
        coverView.layer.cornerRadius = 14
        coverView.layer.masksToBounds = true

        coverImageView.contentMode = .scaleAspectFill
        coverImageView.clipsToBounds = true
        coverImageView.isHidden = true

        tagLabel.text = "# Theme"
        tagLabel.font = .monospacedSystemFont(ofSize: 10, weight: .semibold)
        tagLabel.textColor = .black
        tagLabel.textAlignment = .center
        tagLabel.backgroundColor = .white
        tagLabel.layer.cornerRadius = 12
        tagLabel.layer.masksToBounds = true

        moreButton.setImage(UIImage(named: "com_cell_more")?.withRenderingMode(.alwaysOriginal), for: .normal)
        moreButton.imageView?.contentMode = .scaleAspectFit
        moreButton.addTarget(self, action: #selector(handleMoreTapped), for: .touchUpInside)

        playButton.setImage(UIImage(named: "v_p")?.withRenderingMode(.alwaysOriginal), for: .normal)
        playButton.imageView?.contentMode = .scaleAspectFit
        playButton.addTarget(self, action: #selector(handlePlayTapped), for: .touchUpInside)

        reactionBadgeView.backgroundColor = UIColor.white.withAlphaComponent(0.96)
        reactionBadgeView.layer.cornerRadius = 14
        reactionBadgeView.layer.masksToBounds = true

        reactionButton.setImage(UIImage(named: "reaction_un")?.withRenderingMode(.alwaysOriginal), for: .normal)
        reactionButton.imageView?.contentMode = .scaleAspectFit
        reactionButton.addTarget(self, action: #selector(handleReactionTapped), for: .touchUpInside)

        reactionContentStackView.axis = .horizontal
        reactionContentStackView.alignment = .center
        reactionContentStackView.spacing = 4

        reactionCountLabel.font = .monospacedSystemFont(ofSize: 12, weight: .regular)
        reactionCountLabel.textColor = .black
        reactionCountLabel.adjustsFontSizeToFitWidth = true
        reactionCountLabel.minimumScaleFactor = 0.75

        captionLabel.font = .monospacedSystemFont(ofSize: 12, weight: .regular)
        captionLabel.textColor = .black
        captionLabel.numberOfLines = 2

        contentView.addSubview(cardView)
        cardView.addSubview(coverView)
        coverView.addSubview(coverImageView)
        coverView.addSubview(tagLabel)
        coverView.addSubview(moreButton)
        coverView.addSubview(playButton)
        coverView.addSubview(reactionBadgeView)
        reactionBadgeView.addSubview(reactionContentStackView)
        reactionContentStackView.addArrangedSubview(reactionButton)
        reactionContentStackView.addArrangedSubview(reactionCountLabel)
        cardView.addSubview(captionLabel)

        cardView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        coverView.snp.makeConstraints { make in
            make.leading.trailing.top.equalToSuperview().inset(7)
            make.height.equalTo(181)
        }

        coverImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        tagLabel.snp.makeConstraints { make in
            make.leading.top.equalToSuperview().offset(6)
            make.width.equalTo(64)
            make.height.equalTo(24)
        }

        moreButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-8)
            make.top.equalToSuperview().offset(6)
            make.width.equalTo(34)
            make.height.equalTo(28)
        }

        playButton.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.height.equalTo(46)
        }

        reactionBadgeView.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-6)
            make.bottom.equalToSuperview().offset(-7)
            make.width.equalTo(58)
            make.height.equalTo(28)
        }

        reactionContentStackView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.leading.greaterThanOrEqualToSuperview().offset(6)
            make.trailing.lessThanOrEqualToSuperview().offset(-6)
        }

        reactionButton.snp.makeConstraints { make in
            make.width.height.equalTo(20)
        }

        captionLabel.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(10)
            make.top.equalTo(coverView.snp.bottom).offset(8)
            make.bottom.lessThanOrEqualToSuperview().offset(-10)
        }
    }

    @objc private func handleMoreTapped() {
        onMoreTapped?()
    }

    @objc private func handleReactionTapped() {
        onReactionTapped?()
    }

    @objc private func handlePlayTapped() {
        onPlayTapped?()
    }
}
