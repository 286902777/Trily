import UIKit

@MainActor
final class LoginViewController: UIViewController {
    private let authService: AuthService
    private let accountField = FormControls.textField(placeholder: "账号")
    private let passwordField = FormControls.textField(placeholder: "密码", isSecure: true)

    var onAuthenticated: ((UserRecord) -> Void)?
    var onRegister: (() -> Void)?
    var onForgotPassword: (() -> Void)?

    init(authService: AuthService) {
        self.authService = authService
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

        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false

        let contentView = UIView()
        contentView.translatesAutoresizingMaskIntoConstraints = false

        let title = FormControls.titleLabel("欢迎来到 Trily")
        let subtitle = FormControls.bodyLabel("登录、注册或以游客身份进入，先体验完整产品骨架。")
        let loginButton = FormControls.primaryButton(title: "登录")
        let guestButton = FormControls.secondaryButton(title: "游客登录", systemImage: "person.crop.circle")
        let registerButton = FormControls.secondaryButton(title: "注册账号")
        let forgotButton = FormControls.secondaryButton(title: "忘记密码")

        loginButton.addTarget(self, action: #selector(handleLogin), for: .touchUpInside)
        guestButton.addTarget(self, action: #selector(handleGuest), for: .touchUpInside)
        registerButton.addTarget(self, action: #selector(handleRegister), for: .touchUpInside)
        forgotButton.addTarget(self, action: #selector(handleForgot), for: .touchUpInside)

        let linksStack = UIStackView(arrangedSubviews: [registerButton, forgotButton])
        linksStack.axis = .horizontal
        linksStack.distribution = .equalSpacing

        let stack = UIStackView(arrangedSubviews: [
            title,
            subtitle,
            accountField,
            passwordField,
            loginButton,
            guestButton,
            linksStack
        ])
        stack.axis = .vertical
        stack.spacing = 18
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        contentView.addSubview(stack)

        NSLayoutConstraint.activate([
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            contentView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),

            stack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            stack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 88),
            stack.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -24)
        ])
    }

    @objc private func handleLogin() {
        do {
            let user = try authService.login(account: accountField.text ?? "", password: passwordField.text ?? "")
            onAuthenticated?(user)
        } catch {
            showAlert(title: "无法登录", message: message(for: error))
        }
    }

    @objc private func handleGuest() {
        do {
            onAuthenticated?(try authService.continueAsGuest())
        } catch {
            showAlert(title: "无法游客登录", message: "请稍后再试。")
        }
    }

    @objc private func handleRegister() {
        onRegister?()
    }

    @objc private func handleForgot() {
        onForgotPassword?()
    }

    private func message(for error: Error) -> String {
        switch error as? AuthService.AuthError {
        case .invalidInput:
            return "请输入账号和密码。"
        case .accountNotFound:
            return "账号不存在，请先注册。"
        case .wrongPassword:
            return "密码不正确，请重新输入。"
        case .accountAlreadyExists:
            return "账号已存在。"
        case nil:
            return "请稍后再试。"
        }
    }
}
