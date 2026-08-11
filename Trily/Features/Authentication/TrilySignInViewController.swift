import SnapKit
import UIKit

@MainActor
final class TrilySignInViewController: UIViewController {
    private let authService: AuthService
    private let backgroundImageView = UIImageView(image: UIImage(named: "trily_page_background"))
    private let navigationBar = AppNavigationBar()
    private let signInImageView = UIImageView(image: UIImage(named: "trily_sign_in_title"))
    private let emailField = UITextField()
    private let passwordField = UITextField()
    private let forgotButton = UIButton(type: .custom)
    private let signInButton = UIButton(type: .custom)
    private var isSigningIn = false

    var onAuthenticated: ((MemberRecord) -> Void)?
    var onRegister: (() -> Void)?
    var onForgotPassword: (() -> Void)?
    var onBack: (() -> Void)?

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
        view.backgroundColor = .black
        setupBackground()
        setupNavigationBar()
        setupHeader()
        setupForm()
        setupSignInButton()
    }

    private func setupBackground() {
        backgroundImageView.contentMode = .scaleAspectFill
        backgroundImageView.clipsToBounds = true

        view.addSubview(backgroundImageView)
        backgroundImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    private func setupNavigationBar() {
        navigationBar.configure(
            title: "",
            showsBackButton: true,
            style: .darkTransparent,
            onBack: { [weak self] in
                self?.onBack?()
            }
        )

        view.addSubview(navigationBar)
        navigationBar.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.top.equalTo(view.safeAreaLayoutGuide).offset(12)
        }
    }

    private func setupHeader() {
        signInImageView.contentMode = .scaleAspectFit

        view.addSubview(signInImageView)
        signInImageView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(view.safeAreaLayoutGuide).offset(112)
            make.width.equalTo(148)
            make.height.equalTo(66)
        }
    }

    private func setupForm() {
        let emailLabel = fieldLabel("Email")
        let passwordLabel = fieldLabel("Password")

        configureField(emailField, placeholder: "Enter email address", isSecure: false)
        configureField(passwordField, placeholder: "Enter password", isSecure: true)
        emailField.textContentType = .emailAddress
        passwordField.textContentType = .password

        forgotButton.setTitle("Forgot?", for: .normal)
        forgotButton.setTitleColor(.black, for: .normal)
        forgotButton.titleLabel?.font = .monospacedSystemFont(ofSize: 16, weight: .regular)
        forgotButton.addTarget(self, action: #selector(handleForgot), for: .touchUpInside)

        view.addSubview(emailLabel)
        view.addSubview(emailField)
        view.addSubview(passwordLabel)
        view.addSubview(passwordField)
        view.addSubview(forgotButton)

        emailLabel.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.top.equalTo(signInImageView.snp.bottom).offset(50)
        }

        emailField.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-20)
            make.top.equalTo(emailLabel.snp.bottom).offset(14)
            make.height.equalTo(62)
        }

        passwordLabel.snp.makeConstraints { make in
            make.leading.equalTo(emailField)
            make.top.equalTo(emailField.snp.bottom).offset(38)
        }

        passwordField.snp.makeConstraints { make in
            make.leading.trailing.equalTo(emailField)
            make.top.equalTo(passwordLabel.snp.bottom).offset(14)
            make.height.equalTo(62)
        }

        forgotButton.snp.makeConstraints { make in
            make.trailing.equalTo(passwordField).offset(-8)
            make.top.equalTo(passwordField.snp.bottom).offset(18)
            make.height.equalTo(32)
        }
    }

    private func setupSignInButton() {
        signInButton.setTitle("Sign in", for: .normal)
        signInButton.setTitleColor(.black, for: .normal)
        signInButton.titleLabel?.font = .monospacedSystemFont(ofSize: 20, weight: .bold)
        signInButton.backgroundColor = UIColor(red: 0.91, green: 1.0, blue: 0.43, alpha: 1)
        signInButton.layer.cornerRadius = 31
        signInButton.layer.borderWidth = 1
        signInButton.layer.borderColor = UIColor.white.withAlphaComponent(0.7).cgColor
        signInButton.layer.shadowColor = UIColor(red: 0.91, green: 1.0, blue: 0.43, alpha: 1).cgColor
        signInButton.layer.shadowOpacity = 0.24
        signInButton.layer.shadowOffset = CGSize(width: 0, height: 3)
        signInButton.layer.shadowRadius = 8
        signInButton.addTarget(self, action: #selector(handleLogin), for: .touchUpInside)

        view.addSubview(signInButton)
        signInButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.width.equalTo(230)
            make.height.equalTo(62)
            make.top.greaterThanOrEqualTo(forgotButton.snp.bottom).offset(88).priority(.low)
            make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-123)
        }
    }

    private func fieldLabel(_ text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = .monospacedSystemFont(ofSize: 16, weight: .bold)
        label.textColor = UIColor(red: 0.75, green: 0.62, blue: 1.0, alpha: 1)
        return label
    }

    private func configureField(_ field: UITextField, placeholder: String, isSecure: Bool) {
        field.backgroundColor = UIColor(
            red: 240.0 / 255.0,
            green: 246.0 / 255.0,
            blue: 247.0 / 255.0,
            alpha: 1
        )
        field.layer.cornerRadius = 18
        field.layer.masksToBounds = true
        field.font = .monospacedSystemFont(ofSize: 16, weight: .regular)
        field.textColor = .black
        field.tintColor = .black
        field.isSecureTextEntry = isSecure
        field.autocapitalizationType = .none
        field.autocorrectionType = .no
        field.clearButtonMode = .whileEditing
        field.keyboardType = isSecure ? .default : .emailAddress
        field.enableKeyboardDismissal()
        field.attributedPlaceholder = NSAttributedString(
            string: placeholder,
            attributes: [
                .foregroundColor: UIColor.black.withAlphaComponent(0.5),
                .font: UIFont.monospacedSystemFont(ofSize: 16, weight: .regular)
            ]
        )

        let leftView = UIView(frame: CGRect(x: 0, y: 0, width: 20, height: 62))
        field.leftView = leftView
        field.leftViewMode = .always
    }

    @objc private func handleLogin() {
        guard !isSigningIn else { return }

        view.endEditing(true)
        isSigningIn = true
        showLoading(note: "Signing in...")

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            guard let self else { return }
            do {
                let member = try authService.login(email: emailField.text ?? "", password: passwordField.text ?? "")
                hideLoading(animated: false)
                showToast(title: "Sign in", note: "Signed in successfully.")

                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
                    guard let self else { return }
                    isSigningIn = false
                    onAuthenticated?(member)
                }
            } catch {
                isSigningIn = false
                hideLoading(animated: false)
                showToast(title: "Sign in failed", note: note(for: error))
            }
        }
    }

    @objc private func handleForgot() {
        onForgotPassword?()
    }

    private func note(for error: Error) -> String {
        switch error as? AuthService.AuthError {
        case .invalidInput:
            return "Enter your email and password."
        case .invalidEmail:
            return "Enter a valid email address."
        case .accountNotFound, .wrongPassword:
            return "Email or password is incorrect."
        case .accountAlreadyExists:
            return "This account already exists."
        case .passwordTooShort, nil:
            return "Please try again later."
        }
    }
}
