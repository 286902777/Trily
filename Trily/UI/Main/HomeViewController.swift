import UIKit

@MainActor
final class HomeViewController: UIViewController {
    private let session: AppSession

    init(session: AppSession) {
        self.session = session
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
        navigationBar.configure(title: "首页")

        let name = session.currentUser?.displayName ?? "Trily 用户"
        let accountType = session.currentUser?.isGuest == true ? "游客身份" : "正式账号"
        let title = FormControls.titleLabel("你好，\(name)")
        let subtitle = FormControls.bodyLabel("当前以\(accountType)进入。首页会承载推荐内容、关注更新和产品入口。")

        let stack = UIStackView(arrangedSubviews: [
            makeMetric(title: "关注", value: "0"),
            makeMetric(title: "动态", value: "3"),
            makeMetric(title: "消息", value: "1")
        ])
        stack.axis = .horizontal
        stack.distribution = .fillEqually
        stack.spacing = 12

        let contentStack = UIStackView(arrangedSubviews: [title, subtitle, stack])
        contentStack.axis = .vertical
        contentStack.spacing = 20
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

    private func makeMetric(title: String, value: String) -> UIView {
        let valueLabel = UILabel()
        valueLabel.text = value
        valueLabel.font = .systemFont(ofSize: 24, weight: .bold)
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
