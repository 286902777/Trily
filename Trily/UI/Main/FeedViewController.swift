import SnapKit
import UIKit

@MainActor
final class FeedViewController: UIViewController, UICollectionViewDataSource {
    private let postRepository: PostRepository
    private let navigationBar = AppNavigationBar()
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
        view.backgroundColor = .systemBackground

        navigationBar.configure(title: "动态")
        setupNavigationBar()
        setupCollectionView()
        setupEmptyView()
    }

    private func setupNavigationBar() {
        view.addSubview(navigationBar)
        navigationBar.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.top.equalTo(view.safeAreaLayoutGuide)
        }
    }

    private func setupCollectionView() {
        collectionView.backgroundColor = .systemBackground
        collectionView.alwaysBounceVertical = true
        collectionView.showsVerticalScrollIndicator = false
        collectionView.dataSource = self
        collectionView.register(FeedPostCell.self, forCellWithReuseIdentifier: FeedPostCell.reuseIdentifier)

        view.addSubview(collectionView)
        collectionView.snp.makeConstraints { make in
            make.leading.trailing.bottom.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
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
            heightDimension: .estimated(120)
        )
        let item = NSCollectionLayoutItem(layoutSize: itemSize)
        let group = NSCollectionLayoutGroup.vertical(layoutSize: itemSize, subitems: [item])
        let section = NSCollectionLayoutSection(group: group)
        section.interGroupSpacing = 12
        section.contentInsets = NSDirectionalEdgeInsets(top: 16, leading: 20, bottom: 20, trailing: 20)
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
            withReuseIdentifier: FeedPostCell.reuseIdentifier,
            for: indexPath
        ) as? FeedPostCell else {
            return UICollectionViewCell()
        }

        cell.configure(with: posts[indexPath.item])
        return cell
    }
}

@MainActor
private final class FeedPostCell: UICollectionViewCell {
    static let reuseIdentifier = "FeedPostCell"

    private let cardView = UIView()
    private let contentLabel = UILabel()
    private let metaLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        contentLabel.text = nil
        metaLabel.text = nil
    }

    func configure(with post: PostRecord) {
        contentLabel.text = post.content
        metaLabel.text = "\(post.likeCount) 赞 · \(post.commentCount) 评论"
    }

    private func setupView() {
        contentView.backgroundColor = .clear

        cardView.backgroundColor = .secondarySystemBackground
        cardView.layer.cornerRadius = 8
        cardView.layer.masksToBounds = true

        contentLabel.font = .systemFont(ofSize: 16)
        contentLabel.textColor = .label
        contentLabel.numberOfLines = 0

        metaLabel.font = .systemFont(ofSize: 13)
        metaLabel.textColor = .secondaryLabel
        metaLabel.numberOfLines = 1
        metaLabel.adjustsFontSizeToFitWidth = true
        metaLabel.minimumScaleFactor = 0.8

        contentView.addSubview(cardView)
        cardView.addSubview(contentLabel)
        cardView.addSubview(metaLabel)

        cardView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        contentLabel.snp.makeConstraints { make in
            make.leading.trailing.top.equalToSuperview().inset(16)
        }

        metaLabel.snp.makeConstraints { make in
            make.leading.trailing.equalTo(contentLabel)
            make.top.equalTo(contentLabel.snp.bottom).offset(10)
            make.bottom.equalToSuperview().offset(-16)
        }
    }
}
