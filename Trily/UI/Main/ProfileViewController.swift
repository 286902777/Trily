import UIKit

@MainActor
final class ProfileViewController: UIViewController {
    private let session: AppSession
    private let userRepository: UserRepository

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
    }

    private func setupView() {
        view.backgroundColor = .systemBackground

        let navigationBar = AppNavigationBar()
        navigationBar.configure(title: "个人中心")

        let user = session.currentUser
        let nameLabel = FormControls.titleLabel(user?.displayName ?? "未登录用户")
        let bioText = user?.bio.isEmpty == false ? user?.bio ?? "" : "还没有填写简介。"
        let bioLabel = FormControls.bodyLabel(bioText)
        let accountLabel = FormControls.bodyLabel(user?.isGuest == true ? "游客身份" : "正式账号")

        let stats: UserProfileStats?
        if let user {
            stats = try? userRepository.profileStats(for: user.id)
        } else {
            stats = nil
        }
        let statStack = UIStackView(arrangedSubviews: [
            makeStat(title: "关注", value: "\(stats?.followingCount ?? 0)"),
            makeStat(title: "粉丝", value: "\(stats?.followerCount ?? 0)"),
            makeStat(title: "拉黑", value: "\(stats?.blockedCount ?? 0)")
        ])
        statStack.axis = .horizontal
        statStack.spacing = 12
        statStack.distribution = .fillEqually

        let contentStack = UIStackView(arrangedSubviews: [nameLabel, accountLabel, bioLabel, statStack])
        contentStack.axis = .vertical
        contentStack.spacing = 18
        contentStack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(navigationBar)
        view.addSubview(contentStack)

        NSLayoutConstraint.activate([
            navigationBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            navigationBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            navigationBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),

            contentStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            contentStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            contentStack.topAnchor.constraint(equalTo: navigationBar.bottomAnchor, constant: 28)
        ])
    }

    private func makeStat(title: String, value: String) -> UIView {
        let valueLabel = UILabel()
        valueLabel.text = value
        valueLabel.font = .systemFont(ofSize: 22, weight: .bold)
        valueLabel.textColor = .label
        valueLabel.textAlignment = .center

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 13)
        titleLabel.textColor = .secondaryLabel
        titleLabel.textAlignment = .center

        let stack = UIStackView(arrangedSubviews: [valueLabel, titleLabel])
        stack.axis = .vertical
        stack.spacing = 4
        stack.backgroundColor = .secondarySystemBackground
        stack.layer.cornerRadius = 8
        stack.isLayoutMarginsRelativeArrangement = true
        stack.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 14, leading: 8, bottom: 14, trailing: 8)
        return stack
    }
}
