import UIKit

@MainActor
final class ForgotPasswordViewController: UIViewController {
    private let onBack: () -> Void
    private let accountField = FormControls.textField(placeholder: "账号")

    init(onBack: @escaping () -> Void) {
        self.onBack = onBack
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
        navigationBar.configure(title: "忘记密码", showsBackButton: true, onBack: onBack)

        let title = FormControls.titleLabel("找回密码")
        let subtitle = FormControls.bodyLabel("当前版本先保留本地流程，后续可接入短信或邮箱验证码。")
        let submitButton = FormControls.primaryButton(title: "提交")
        submitButton.addTarget(self, action: #selector(handleSubmit), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [title, subtitle, accountField, submitButton])
        stack.axis = .vertical
        stack.spacing = 18
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(navigationBar)
        view.addSubview(stack)

        NSLayoutConstraint.activate([
            navigationBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            navigationBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            navigationBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),

            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            stack.topAnchor.constraint(equalTo: navigationBar.bottomAnchor, constant: 36)
        ])
    }

    @objc private func handleSubmit() {
        guard let account = accountField.text, !account.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            showAlert(title: "无法提交", message: "请输入账号。")
            return
        }
        showAlert(title: "已收到", message: "密码找回服务会在接入后继续完善。")
    }
}
