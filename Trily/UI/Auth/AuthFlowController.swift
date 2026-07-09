import UIKit

@MainActor
final class AuthFlowController: UIViewController {
    private let authService: AuthService
    private let userRepository: UserRepository
    private let containerView = UIView()
    private var stack: [UIViewController] = []

    var onAuthenticated: ((UserRecord) -> Void)?
    var visibleViewController: UIViewController? { stack.last }

    init(authService: AuthService, userRepository: UserRepository) {
        self.authService = authService
        self.userRepository = userRepository
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
        if stack.isEmpty {
            setRoot(makeLoginViewController())
        }
    }

    func setRoot(_ viewController: UIViewController) {
        loadViewIfNeeded()
        stack.forEach(removeChild)
        stack = [viewController]
        addChild(viewController, to: containerView)
    }

    func push(_ viewController: UIViewController) {
        loadViewIfNeeded()
        if let current = stack.last {
            removeChild(current)
        }
        stack.append(viewController)
        addChild(viewController, to: containerView)
    }

    func pop() {
        guard stack.count > 1, let current = stack.popLast() else { return }
        removeChild(current)
        if let previous = stack.last {
            addChild(previous, to: containerView)
        }
    }

    private func setupView() {
        view.backgroundColor = .systemBackground
        containerView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(containerView)

        NSLayoutConstraint.activate([
            containerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            containerView.topAnchor.constraint(equalTo: view.topAnchor),
            containerView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func addChild(_ child: UIViewController, to container: UIView) {
        addChild(child)
        container.addSubview(child.view)
        child.view.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            child.view.leadingAnchor.constraint(equalTo: container.leadingAnchor),
            child.view.trailingAnchor.constraint(equalTo: container.trailingAnchor),
            child.view.topAnchor.constraint(equalTo: container.topAnchor),
            child.view.bottomAnchor.constraint(equalTo: container.bottomAnchor)
        ])
        child.didMove(toParent: self)
    }

    private func removeChild(_ child: UIViewController) {
        child.willMove(toParent: nil)
        child.view.removeFromSuperview()
        child.removeFromParent()
    }

    private func makeLoginViewController() -> LoginViewController {
        let controller = LoginViewController(authService: authService)
        controller.onAuthenticated = { [weak self] user in
            self?.onAuthenticated?(user)
        }
        controller.onRegister = { [weak self] in
            guard let self else { return }
            self.push(self.makeRegisterViewController())
        }
        controller.onForgotPassword = { [weak self] in
            guard let self else { return }
            self.push(ForgotPasswordViewController(onBack: { [weak self] in self?.pop() }))
        }
        return controller
    }

    private func makeRegisterViewController() -> RegisterViewController {
        let controller = RegisterViewController(authService: authService, onBack: { [weak self] in
            self?.pop()
        })
        controller.onRegistered = { [weak self] user in
            guard let self else { return }
            let profileSetup = ProfileSetupViewController(user: user, userRepository: self.userRepository, onBack: { [weak self] in
                self?.pop()
            }, onCompleted: { [weak self] user in
                self?.onAuthenticated?(user)
            })
            self.push(profileSetup)
        }
        return controller
    }
}
