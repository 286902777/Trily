import SnapKit
import UIKit

@MainActor
final class RegisterViewController: UIViewController {
    private let authService: AuthService
    private let onBack: () -> Void
    private let backgroundImageView = UIImageView(image: UIImage(named: "c_bg"))
    private let navigationBar = AppNavigationBar()
    private let signUpImageView = UIImageView(image: UIImage(named: "sign_up"))
    private let accountField = UITextField()
    private let passwordField = UITextField()
    private let confirmPasswordField = UITextField()
    private let signUpButton = UIButton(type: .system)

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
        view.backgroundColor = .black
        setupBackground()
        setupNavigationBar()
        setupHeader()
        setupForm()
        setupSignUpButton()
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
            onBack: onBack
        )

        view.addSubview(navigationBar)
        navigationBar.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.top.equalTo(view.safeAreaLayoutGuide).offset(32)
        }
    }

    private func setupHeader() {
        signUpImageView.contentMode = .scaleAspectFit

        view.addSubview(signUpImageView)
        signUpImageView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(view.safeAreaLayoutGuide).offset(112)
            make.width.equalTo(148)
            make.height.equalTo(66)
        }
    }

    private func setupForm() {
        let emailLabel = fieldLabel("Email")
        let passwordLabel = fieldLabel("Password")

        configureField(accountField, placeholder: "Enter email address", isSecure: false)
        configureField(passwordField, placeholder: "Enter new password", isSecure: true)
        configureField(confirmPasswordField, placeholder: "Enter new password again", isSecure: true)

        view.addSubview(emailLabel)
        view.addSubview(accountField)
        view.addSubview(passwordLabel)
        view.addSubview(passwordField)
        view.addSubview(confirmPasswordField)

        emailLabel.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.top.equalTo(signUpImageView.snp.bottom).offset(50)
        }

        accountField.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-20)
            make.top.equalTo(emailLabel.snp.bottom).offset(14)
            make.height.equalTo(62)
        }

        passwordLabel.snp.makeConstraints { make in
            make.leading.equalTo(accountField)
            make.top.equalTo(accountField.snp.bottom).offset(38)
        }

        passwordField.snp.makeConstraints { make in
            make.leading.trailing.equalTo(accountField)
            make.top.equalTo(passwordLabel.snp.bottom).offset(14)
            make.height.equalTo(62)
        }

        confirmPasswordField.snp.makeConstraints { make in
            make.leading.trailing.equalTo(accountField)
            make.top.equalTo(passwordField.snp.bottom).offset(14)
            make.height.equalTo(62)
        }
    }

    private func setupSignUpButton() {
        signUpButton.setTitle("Sign up", for: .normal)
        signUpButton.setTitleColor(.black, for: .normal)
        signUpButton.titleLabel?.font = .monospacedSystemFont(ofSize: 20, weight: .bold)
        signUpButton.backgroundColor = UIColor(red: 0.91, green: 1.0, blue: 0.43, alpha: 1)
        signUpButton.layer.cornerRadius = 31
        signUpButton.layer.borderWidth = 1
        signUpButton.layer.borderColor = UIColor.white.withAlphaComponent(0.7).cgColor
        signUpButton.layer.shadowColor = UIColor(red: 0.91, green: 1.0, blue: 0.43, alpha: 1).cgColor
        signUpButton.layer.shadowOpacity = 0.24
        signUpButton.layer.shadowOffset = CGSize(width: 0, height: 3)
        signUpButton.layer.shadowRadius = 8
        signUpButton.addTarget(self, action: #selector(handleRegister), for: .touchUpInside)

        view.addSubview(signUpButton)
        signUpButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.width.equalTo(230)
            make.height.equalTo(62)
            make.top.greaterThanOrEqualTo(confirmPasswordField.snp.bottom).offset(88).priority(.low)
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
        field.backgroundColor = UIColor(red: 0.12, green: 0.12, blue: 0.12, alpha: 0.98)
        field.layer.cornerRadius = 18
        field.layer.masksToBounds = true
        field.font = .monospacedSystemFont(ofSize: 16, weight: .regular)
        field.textColor = .white
        field.tintColor = UIColor(red: 0.91, green: 1.0, blue: 0.43, alpha: 1)
        field.isSecureTextEntry = isSecure
        field.autocapitalizationType = .none
        field.autocorrectionType = .no
        field.clearButtonMode = .whileEditing
        field.keyboardType = isSecure ? .default : .emailAddress
        field.attributedPlaceholder = NSAttributedString(
            string: placeholder,
            attributes: [
                .foregroundColor: UIColor.white.withAlphaComponent(0.42),
                .font: UIFont.monospacedSystemFont(ofSize: 16, weight: .regular)
            ]
        )

        let leftView = UIView(frame: CGRect(x: 0, y: 0, width: 20, height: 62))
        field.leftView = leftView
        field.leftViewMode = .always
    }

    @objc private func handleRegister() {
        guard passwordField.text == confirmPasswordField.text else {
            showToast(title: "Sign up failed", message: "The passwords do not match.")
            return
        }

        do {
            let user = try authService.register(account: accountField.text ?? "", password: passwordField.text ?? "")
            onRegistered?(user)
        } catch {
            let message = (error as? AuthService.AuthError) == .accountAlreadyExists ? "This account already exists. Please sign in." : "Enter your email and password."
            showToast(title: "Sign up failed", message: message)
        }
    }
}
