import UIKit

@MainActor
final class ProfileSetupViewController: UIViewController {
    private let user: UserRecord
    private weak var userRepository: UserRepository?
    private let onBack: () -> Void
    private let onCompleted: (UserRecord) -> Void
    private let nameField = FormControls.textField(placeholder: "昵称")
    private let bioField = FormControls.textField(placeholder: "个人简介")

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
        nameField.text = user.displayName == "新用户" ? "" : user.displayName
        bioField.text = user.bio

        let navigationBar = AppNavigationBar()
        navigationBar.configure(title: "个人资料", showsBackButton: true, onBack: onBack)

        let title = FormControls.titleLabel("设置个人资料")
        let subtitle = FormControls.bodyLabel("填写昵称和简介，让个人中心先有基础资料。")
        let saveButton = FormControls.primaryButton(title: "保存并进入")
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
            navigationBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),

            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            stack.topAnchor.constraint(equalTo: navigationBar.bottomAnchor, constant: 36)
        ])
    }

    @objc private func handleSave() {
        let displayName = (nameField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !displayName.isEmpty else {
            showAlert(title: "无法保存", message: "请输入昵称。")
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
            showAlert(title: "无法保存", message: "资料保存失败，请稍后再试。")
        }
    }
}
