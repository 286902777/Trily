import UIKit

@MainActor
final class ProfileSetupViewController: UIViewController {
    private let user: UserRecord
    private weak var userRepository: UserRepository?
    private let onBack: () -> Void
    private let onCompleted: (UserRecord) -> Void
    private let nameField = FormControls.textField(placeholder: "Display name")
    private let bioField = FormControls.textField(placeholder: "Bio")

    init(
        user: UserRecord,
        userRepository: UserRepository?,
        onBack: @escaping () -> Void,
        onCompleted: @escaping (UserRecord) -> Void
    ) {
        self.user = user
        self.userRepository = userRepository
        self.onBack = onBack
        self.onCompleted = onCompleted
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
        nameField.text = user.displayName == "New User" ? "" : user.displayName
        bioField.text = user.bio

        let navigationBar = AppNavigationBar()
        navigationBar.configure(title: "Profile", showsBackButton: true, onBack: onBack)

        let title = FormControls.titleLabel("Set Up Profile")
        let subtitle = FormControls.bodyLabel("Add a display name and bio before entering your profile.")
        let saveButton = FormControls.primaryButton(title: "Save and Continue")
        saveButton.addTarget(self, action: #selector(handleSave), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [title, subtitle, nameField, bioField, saveButton])
        stack.axis = .vertical
        stack.spacing = 18
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(navigationBar)
        view.addSubview(stack)

        NSLayoutConstraint.activate([
            navigationBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            navigationBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            navigationBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),

            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            stack.topAnchor.constraint(equalTo: navigationBar.bottomAnchor, constant: 36)
        ])
    }

    @objc private func handleSave() {
        let displayName = (nameField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !displayName.isEmpty else {
            showToast(title: "Unable to save", message: "Enter a display name.")
            return
        }

        do {
            guard let userRepository else {
                throw UserRepository.RepositoryError.userNotFound
            }
            let updated = try userRepository.updateProfile(
                userID: user.id,
                displayName: displayName,
                bio: bioField.text ?? "",
                avatarName: "person.crop.circle"
            )
            onCompleted(updated)
        } catch {
            showToast(title: "Unable to save", message: "Profile save failed. Please try again later.")
        }
    }
}
