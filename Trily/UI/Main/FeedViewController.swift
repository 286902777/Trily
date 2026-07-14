import SnapKit
import UIKit

@MainActor
final class FeedViewController: UIViewController, UICollectionViewDataSource {
    private let postRepository: PostRepository
    private let backgroundImageView = UIImageView(image: UIImage(named: "c_bg"))
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let addButton = UIButton(type: .custom)
    private let emptyView = TEmptyView()
    private lazy var collectionView = UICollectionView(
        frame: .zero,
        collectionViewLayout: Self.makeLayout()
    )
    private var posts: [PostRecord] = []

    init(postRepository: PostRepository) {
        self.postRepository = postRepository
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        loadPosts()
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
        titleLabel.text = "Video"
        titleLabel.font = .monospacedSystemFont(ofSize: 19, weight: .bold)
        titleLabel.textColor = .white

        subtitleLabel.text = "Discover more wonderful\nvideos"
        subtitleLabel.font = .monospacedSystemFont(ofSize: 13, weight: .regular)
        subtitleLabel.textColor = .white
        subtitleLabel.numberOfLines = 2

        let headerStack = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel])
        headerStack.axis = .vertical
        headerStack.alignment = .leading
        headerStack.spacing = 8

        let plusImage = UIImage(systemName: "plus", withConfiguration: UIImage.SymbolConfiguration(pointSize: 18, weight: .bold))
        addButton.setImage(plusImage, for: .normal)
        addButton.tintColor = .white
        addButton.backgroundColor = UIColor.white.withAlphaComponent(0.16)
        addButton.layer.cornerRadius = 26
        addButton.layer.borderWidth = 1
        addButton.layer.borderColor = UIColor.white.withAlphaComponent(0.14).cgColor
        addButton.layer.shadowColor = UIColor.white.cgColor
        addButton.layer.shadowOpacity = 0.18
        addButton.layer.shadowOffset = CGSize(width: 0, height: 0)
        addButton.layer.shadowRadius = 8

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
        collectionView.contentInsetAdjustmentBehavior = .never
        collectionView.dataSource = self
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

    private func loadPosts() {
        posts = (try? postRepository.fetchPosts()) ?? []
    }

    private static func makeLayout() -> UICollectionViewLayout {
        let itemSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1),
            heightDimension: .fractionalHeight(1)
        )
        let item = NSCollectionLayoutItem(layoutSize: itemSize)

        let groupSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1),
            heightDimension: .absolute(238)
        )
        let group = NSCollectionLayoutGroup.vertical(layoutSize: groupSize, subitems: [item])

        let section = NSCollectionLayoutSection(group: group)
        section.interGroupSpacing = 16
        section.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 20, bottom: 24, trailing: 20)
        return UICollectionViewCompositionalLayout(section: section)
    }

    private func updateEmptyState() {
        emptyView.isHidden = !posts.isEmpty
        collectionView.isHidden = posts.isEmpty
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        posts.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: VideoFeedCell.reuseIdentifier,
            for: indexPath
        ) as? VideoFeedCell else {
            return UICollectionViewCell()
        }

        cell.configure(with: posts[indexPath.item])
        return cell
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
    private let likeBadgeView = UIView()
    private let likeIconImageView = UIImageView()
    private let likeCountLabel = UILabel()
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
        coverImageView.image = nil
        coverImageView.isHidden = true
        captionLabel.text = nil
        likeCountLabel.text = nil
    }

    func configure(with post: PostRecord) {
        let coverImage = UIImage(named: post.imageName)
        coverImageView.image = coverImage
        coverImageView.isHidden = coverImage == nil
        captionLabel.text = post.content
        likeCountLabel.text = "\(post.likeCount)"
    }

    private func setupView() {
        contentView.backgroundColor = .clear

        cardView.backgroundColor = UIColor(red: 0.10, green: 0.11, blue: 0.10, alpha: 0.94)
        cardView.layer.cornerRadius = 18
        cardView.layer.borderWidth = 1
        cardView.layer.borderColor = UIColor.white.withAlphaComponent(0.13).cgColor
        cardView.layer.shadowColor = UIColor.white.cgColor
        cardView.layer.shadowOpacity = 0.16
        cardView.layer.shadowOffset = CGSize(width: 0, height: 0)
        cardView.layer.shadowRadius = 8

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

        moreButton.setTitle("...", for: .normal)
        moreButton.setTitleColor(.white, for: .normal)
        moreButton.titleLabel?.font = .monospacedSystemFont(ofSize: 18, weight: .bold)

        let playImage = UIImage(systemName: "play.fill", withConfiguration: UIImage.SymbolConfiguration(pointSize: 20, weight: .bold))
        playButton.setImage(playImage, for: .normal)
        playButton.tintColor = .white
        playButton.backgroundColor = UIColor(red: 0.91, green: 0.74, blue: 0.25, alpha: 0.78)
        playButton.layer.cornerRadius = 27
        playButton.contentEdgeInsets = UIEdgeInsets(top: 0, left: 4, bottom: 0, right: 0)

        likeBadgeView.backgroundColor = UIColor.white.withAlphaComponent(0.96)
        likeBadgeView.layer.cornerRadius = 16
        likeBadgeView.layer.masksToBounds = true

        configureLikeIcon()

        likeCountLabel.font = .monospacedSystemFont(ofSize: 12, weight: .regular)
        likeCountLabel.textColor = .black
        likeCountLabel.adjustsFontSizeToFitWidth = true
        likeCountLabel.minimumScaleFactor = 0.75

        captionLabel.font = .monospacedSystemFont(ofSize: 12, weight: .regular)
        captionLabel.textColor = .white
        captionLabel.numberOfLines = 2

        contentView.addSubview(cardView)
        cardView.addSubview(coverView)
        coverView.addSubview(coverImageView)
        coverView.addSubview(tagLabel)
        coverView.addSubview(moreButton)
        coverView.addSubview(playButton)
        coverView.addSubview(likeBadgeView)
        likeBadgeView.addSubview(likeIconImageView)
        likeBadgeView.addSubview(likeCountLabel)
        cardView.addSubview(captionLabel)

        cardView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        coverView.snp.makeConstraints { make in
            make.leading.trailing.top.equalToSuperview().inset(7)
            make.height.equalTo(188)
        }

        coverImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        tagLabel.snp.makeConstraints { make in
            make.leading.top.equalToSuperview().offset(10)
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
            make.width.height.equalTo(54)
        }

        likeBadgeView.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-12)
            make.bottom.equalToSuperview().offset(-14)
            make.width.equalTo(64)
            make.height.equalTo(32)
        }

        likeIconImageView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(8)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(20)
        }

        likeCountLabel.snp.makeConstraints { make in
            make.leading.equalTo(likeIconImageView.snp.trailing).offset(4)
            make.trailing.equalToSuperview().offset(-8)
            make.centerY.equalToSuperview()
        }

        captionLabel.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(10)
            make.top.equalTo(coverView.snp.bottom).offset(8)
            make.bottom.lessThanOrEqualToSuperview().offset(-10)
        }
    }

    private func configureLikeIcon() {
        if let image = UIImage(named: "like") {
            likeIconImageView.image = image
        } else {
            likeIconImageView.image = UIImage(systemName: "heart.fill")
            likeIconImageView.tintColor = UIColor(red: 1.0, green: 0.33, blue: 0.38, alpha: 1)
        }

        likeIconImageView.contentMode = .scaleAspectFit
    }
}
