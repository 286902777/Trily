import SnapKit
import UIKit

@MainActor
final class HomeViewController: UIViewController {
    private let session: AppSession
    private let postRepository: PostRepository
    private let backgroundImageView = UIImageView(image: UIImage(named: "c_bg"))
    private let avatarImageView = UIImageView(image: UIImage(named: "home_avatar"))
    private let nameLabel = UILabel()
    private let welcomeLabel = UILabel()
    private let aiCardView = UIView()
    private let aiBackgroundImageView = UIImageView(image: UIImage(named: "chat_bg"))
    private let aiPersonImageView = UIImageView(image: UIImage(named: "pople_bg"))
    private let aiTitleLabel = UILabel()
    private let aiBodyLabel = UILabel()
    private let beginButton = UIButton(type: .custom)
    private let sectionTitleLabel = UILabel()
    private let addButton = UIButton(type: .custom)
    private lazy var collectionView = UICollectionView(frame: .zero, collectionViewLayout: makeRecommendationsLayout())
    private var dataSource: UICollectionViewDiffableDataSource<Int, HomeRecommendation>?

    private var recommendations: [HomeRecommendation] = [
        HomeRecommendation(imageName: "home_like_park", caption: "Setting out is always the most meaningful thing."),
        HomeRecommendation(imageName: "home_like_castle", caption: "Setting out is always the most meaningful thing."),
        HomeRecommendation(imageName: "home_like_pool", caption: "Setting out is always the most meaningful thing."),
        HomeRecommendation(imageName: "home_like_sunset", caption: "Setting out is always the most meaningful thing.")
    ]

    init(session: AppSession, postRepository: PostRepository) {
        self.session = session
        self.postRepository = postRepository
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
        reloadRecommendations()
        applyRecommendations()
    }

    private func setupView() {
        view.backgroundColor = .black
        setupBackground()
        setupProfileHeader()
        setupAICard()
        setupRecommendationHeader()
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

    private func setupProfileHeader() {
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
            make.trailing.equalToSuperview().offset(1)
            make.bottom.equalToSuperview().offset(16)
            make.width.equalTo(132)
            make.height.equalTo(176)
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

    private func setupRecommendationHeader() {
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
        addButton.addTarget(self, action: #selector(openReleaseVideo), for: .touchUpInside)

        view.addSubview(sectionTitleLabel)
        view.addSubview(addButton)

        sectionTitleLabel.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.top.equalTo(aiCardView.snp.bottom).offset(24)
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
        collectionView.contentInsetAdjustmentBehavior = .never
        collectionView.delegate = self
        collectionView.register(HomeRecommendationCell.self, forCellWithReuseIdentifier: HomeRecommendationCell.reuseIdentifier)

        dataSource = UICollectionViewDiffableDataSource<Int, HomeRecommendation>(
            collectionView: collectionView
        ) { collectionView, indexPath, recommendation in
            guard let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: HomeRecommendationCell.reuseIdentifier,
                for: indexPath
            ) as? HomeRecommendationCell else {
                return UICollectionViewCell()
            }
            cell.configure(with: recommendation)
            return cell
        }

        view.addSubview(collectionView)
        collectionView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.top.equalTo(sectionTitleLabel.snp.bottom).offset(17)
            make.bottom.equalToSuperview()
        }
    }

    private func applyRecommendations() {
        var snapshot = NSDiffableDataSourceSnapshot<Int, HomeRecommendation>()
        snapshot.appendSections([0])
        snapshot.appendItems(recommendations)
        dataSource?.apply(snapshot, animatingDifferences: false)
    }

    private func reloadRecommendations() {
        let posts = (try? postRepository.fetchPosts()) ?? []
        let postRecommendations = posts.map {
            HomeRecommendation(imageName: $0.imageName, caption: $0.content)
        }
        guard !postRecommendations.isEmpty else { return }
        recommendations = postRecommendations
    }

    private func refreshAfterPostCreated() {
        reloadRecommendations()
        applyRecommendations()
    }

    private func makeRecommendationsLayout() -> UICollectionViewLayout {
        let itemSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1.0),
            heightDimension: .fractionalHeight(1.0)
        )
        let item = NSCollectionLayoutItem(layoutSize: itemSize)

        let groupSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1.0),
            heightDimension: .absolute(233)
        )
        let group = NSCollectionLayoutGroup.horizontal(layoutSize: groupSize, subitem: item, count: 2)
        group.interItemSpacing = .fixed(20)

        let section = NSCollectionLayoutSection(group: group)
        section.interGroupSpacing = 15
        section.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 20, bottom: 24, trailing: 20)
        return UICollectionViewCompositionalLayout(section: section)
    }

    private func displayName() -> String {
        guard let name = session.currentUser?.displayName.trimmingCharacters(in: .whitespacesAndNewlines), !name.isEmpty else {
            return "Zach Estes"
        }
        return name
    }

    @objc private func openReleaseVideo() {
        let controller = ReleaseVideoViewController(
            session: session,
            postRepository: postRepository,
            onPostCreated: { [weak self] in
                self?.refreshAfterPostCreated()
            }
        )
        navigationController?.pushViewController(controller, animated: true)
    }

    private func openVideoPlayer(for recommendation: HomeRecommendation) {
        let controller = VideoPlaybackViewController(
            videoURL: LocalVideoStore.localVideoURL(from: recommendation.imageName),
            fallbackImageName: recommendation.imageName,
            caption: recommendation.caption,
            authorName: displayName()
        )
        controller.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(controller, animated: true)
    }
}

extension HomeViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let recommendation = dataSource?.itemIdentifier(for: indexPath) else { return }
        collectionView.deselectItem(at: indexPath, animated: true)
        openVideoPlayer(for: recommendation)
    }
}

nonisolated private struct HomeRecommendation: Hashable, Sendable {
    let id = UUID()
    let imageName: String
    let caption: String
}

private final class HomeRecommendationCell: UICollectionViewCell {
    static let reuseIdentifier = "HomeRecommendationCell"

    private let imageView = UIImageView()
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
        captionLabel.text = nil
    }

    func configure(with recommendation: HomeRecommendation) {
        if let videoURL = LocalVideoStore.localVideoURL(from: recommendation.imageName) {
            imageView.image = VideoThumbnailGenerator.thumbnail(from: videoURL)
        } else {
            imageView.image = UIImage(named: recommendation.imageName) ?? UIImage(named: "home_like_park")
        }
        captionLabel.text = recommendation.caption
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

        captionLabel.font = .monospacedSystemFont(ofSize: 10, weight: .regular)
        captionLabel.textColor = .white
        captionLabel.numberOfLines = 2

        contentView.addSubview(imageView)
        contentView.addSubview(captionLabel)

        imageView.snp.makeConstraints { make in
            make.leading.trailing.top.equalToSuperview().inset(8)
            make.height.equalTo(imageView.snp.width).multipliedBy(180.0 / 140.0)
        }

        captionLabel.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(8)
            make.top.equalTo(imageView.snp.bottom).offset(9)
            make.bottom.lessThanOrEqualToSuperview().offset(-8)
        }
    }
}
