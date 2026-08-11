import SnapKit
import UIKit

@MainActor
final class TrilyPasswordResetViewController: UIViewController {
    private let authService: AuthService
    private let onBack: () -> Void
    private let backgroundImageView = UIImageView(image: UIImage(named: "trily_page_background"))
    private let navigationBar = AppNavigationBar()
    private let titleImageView = UIImageView(image: UIImage(named: "trily_forgot_password_title"))
    private let emailField = UITextField()
    private let passwordField = UITextField()
    private let confirmPasswordField = UITextField()
    private let saveButton = UIButton(type: .custom)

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
        setupBackButton()
        setupHeader()
        setupForm()
        setupSaveButton()
    }

    private func setupBackground() {
        backgroundImageView.contentMode = .scaleAspectFill
        backgroundImageView.clipsToBounds = true

        view.addSubview(backgroundImageView)
        backgroundImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    private func setupBackButton() {
        navigationBar.configure(
            title: "",
            showsBackButton: true,
            style: .darkTitle,
            onBack: { [weak self] in
                self?.handleBack()
            }
        )

        view.addSubview(navigationBar)
        navigationBar.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-20)
            make.top.equalTo(view.safeAreaLayoutGuide).offset(12)
        }
    }

    private func setupHeader() {
        titleImageView.contentMode = .scaleAspectFit

        view.addSubview(titleImageView)
        titleImageView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(view.safeAreaLayoutGuide).offset(74)
            make.width.equalTo(211)
            make.height.equalTo(78)
        }
    }

    private func setupForm() {
        let emailLabel = fieldLabel("Email")
        let passwordLabel = fieldLabel("Password")

        configureField(emailField, placeholder: "Enter email address", isSecure: false)
        configureField(passwordField, placeholder: "Enter new password", isSecure: true)
        configureField(confirmPasswordField, placeholder: "Enter new password again", isSecure: true)
        emailField.textContentType = .emailAddress
        passwordField.textContentType = .newPassword
        confirmPasswordField.textContentType = .newPassword

        view.addSubview(emailLabel)
        view.addSubview(emailField)
        view.addSubview(passwordLabel)
        view.addSubview(passwordField)
        view.addSubview(confirmPasswordField)

        emailLabel.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.top.equalTo(titleImageView.snp.bottom).offset(40)
        }

        emailField.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-20)
            make.top.equalTo(emailLabel.snp.bottom).offset(16)
            make.height.equalTo(62)
        }

        passwordLabel.snp.makeConstraints { make in
            make.leading.equalTo(emailField)
            make.top.equalTo(emailField.snp.bottom).offset(38)
        }

        passwordField.snp.makeConstraints { make in
            make.leading.trailing.equalTo(emailField)
            make.top.equalTo(passwordLabel.snp.bottom).offset(16)
            make.height.equalTo(62)
        }

        confirmPasswordField.snp.makeConstraints { make in
            make.leading.trailing.equalTo(emailField)
            make.top.equalTo(passwordField.snp.bottom).offset(15)
            make.height.equalTo(62)
        }
    }

    private func setupSaveButton() {
        saveButton.setTitle("Save", for: .normal)
        saveButton.setTitleColor(.black, for: .normal)
        saveButton.titleLabel?.font = .monospacedSystemFont(ofSize: 20, weight: .bold)
        saveButton.backgroundColor = UIColor(red: 0.91, green: 1.0, blue: 0.43, alpha: 1)
        saveButton.layer.cornerRadius = 31
        saveButton.layer.borderWidth = 1
        saveButton.layer.borderColor = UIColor.white.withAlphaComponent(0.7).cgColor
        saveButton.layer.shadowColor = UIColor(red: 0.91, green: 1.0, blue: 0.43, alpha: 1).cgColor
        saveButton.layer.shadowOpacity = 0.24
        saveButton.layer.shadowOffset = CGSize(width: 0, height: 3)
        saveButton.layer.shadowRadius = 8
        saveButton.addTarget(self, action: #selector(handleSubmit), for: .touchUpInside)

        view.addSubview(saveButton)
        saveButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.width.equalTo(230)
            make.height.equalTo(62)
            make.top.greaterThanOrEqualTo(confirmPasswordField.snp.bottom).offset(32)
            make.bottom.lessThanOrEqualTo(view.safeAreaLayoutGuide).offset(-28)
            make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-40).priority(.high)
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

    @objc private func handleBack() {
        onBack()
    }

    @objc private func handleSubmit() {
        let email = emailField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let password = passwordField.text ?? ""
        let confirmPassword = confirmPasswordField.text ?? ""

        guard !email.isEmpty else {
            showToast(title: "Unable to save", note: "Enter your email.")
            return
        }

        guard password.count >= 6 else {
            showToast(title: "Unable to save", note: "Password must be at least 6 characters.")
            return
        }

        guard password == confirmPassword else {
            showToast(title: "Unable to save", note: "The passwords are different.")
            return
        }

        do {
            try authService.resetPassword(email: email, newPassword: password)
            showToast(title: "Saved", note: "Password reset successfully.")
            onBack()
        } catch {
            showToast(title: "Unable to save", note: note(for: error))
        }
    }

    private func note(for error: Error) -> String {
        switch error as? AuthService.AuthError {
        case .accountNotFound:
            return "This account is not registered."
        case .passwordTooShort:
            return "Password must be at least 6 characters."
        case .invalidEmail:
            return "Enter a valid email address."
        default:
            return "Enter your email and new password."
        }
    }
}
