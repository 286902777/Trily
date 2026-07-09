import UIKit

@MainActor
final class RegisterViewController: UIViewController {
    private let authService: AuthService
    private let onBack: () -> Void
    private let accountField = FormControls.textField(placeholder: "账号")
    private let passwordField = FormControls.textField(placeholder: "密码", isSecure: true)
    private let confirmPasswordField = FormControls.textField(placeholder: "确认密码", isSecure: true)

    var onRegistered: ((UserRecord) -> Void)?

    init(authService: AuthService, onBack: @escaping () -> Void) {
        self.authService = authService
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
        navigationBar.configure(title: "注册", showsBackButton: true, onBack: onBack)

        let title = FormControls.titleLabel("创建账号")
        let subtitle = FormControls.bodyLabel("注册后先完善个人资料，再进入主界面。")
        let registerButton = FormControls.primaryButton(title: "下一步")
        registerButton.addTarget(self, action: #selector(handleRegister), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [
            title,
            subtitle,
            accountField,
            passwordField,
            confirmPasswordField,
            registerButton
        ])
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

    @objc private func handleRegister() {
        guard passwordField.text == confirmPasswordField.text else {
            showAlert(title: "无法注册", message: "两次输入的密码不一致。")
            return
        }

        do {
            let user = try authService.register(account: accountField.text ?? "", password: passwordField.text ?? "")
            onRegistered?(user)
        } catch {
            let message = (error as? AuthService.AuthError) == .accountAlreadyExists ? "账号已注册，请直接登录。" : "请输入账号和密码。"
            showAlert(title: "无法注册", message: message)
        }
    }
}
