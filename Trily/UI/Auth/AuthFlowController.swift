import UIKit

@MainActor
final class AuthFlowController: UINavigationController {
    private let authService: AuthService
    private let userRepository: UserRepository

    var onAuthenticated: ((UserRecord) -> Void)?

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
        setNavigationBarHidden(true, animated: false)
        interactivePopGestureRecognizer?.isEnabled = true

        if viewControllers.isEmpty {
            setViewControllers([makeAuthEntryViewController()], animated: false)
        }
    }

    private func makeAuthEntryViewController() -> AuthEntryViewController {
        let controller = AuthEntryViewController()
        controller.onEULA = { [weak self, weak controller] in
            guard let self, let controller else { return }
            self.pushViewController(self.makeEULAViewController(acceptingAgreementFor: controller), animated: true)
        }
        controller.onLogin = { [weak self] in
            guard let self else { return }
            self.pushViewController(self.makeLoginViewController(), animated: true)
        }
        controller.onContinueAsGuest = { [weak self, weak controller] in
            guard let self else { return }
            do {
                let user = try self.authService.continueAsGuest()
                self.onAuthenticated?(user)
            } catch {
                controller?.showToast(title: "Unable to continue", message: "Please try again later.")
            }
        }
        controller.onRegister = { [weak self] in
            guard let self else { return }
            self.pushViewController(self.makeRegisterViewController(), animated: true)
        }
        return controller
    }

    private func makeEULAViewController(acceptingAgreementFor entryController: AuthEntryViewController) -> EULAViewController {
        let controller = EULAViewController()
        controller.onBack = { [weak self] in
            self?.popViewController(animated: true)
        }
        controller.onCancel = { [weak self] in
            self?.popViewController(animated: true)
        }
        controller.onAgree = { [weak self, weak entryController] in
            entryController?.acceptAgreements()
            self?.popViewController(animated: true)
        }
        return controller
    }

    private func makeLoginViewController() -> LoginViewController {
        let controller = LoginViewController(authService: authService)
        controller.onAuthenticated = { [weak self] user in
            self?.onAuthenticated?(user)
        }
        controller.onBack = { [weak self] in
            self?.popViewController(animated: true)
        }
        controller.onRegister = { [weak self] in
            guard let self else { return }
            self.pushViewController(self.makeRegisterViewController(), animated: true)
        }
        controller.onForgotPassword = { [weak self] in
            guard let self else { return }
            self.pushViewController(ForgotPasswordViewController(authService: self.authService, onBack: { [weak self] in
                self?.popViewController(animated: true)
            }), animated: true)
        }
        return controller
    }

    private func makeRegisterViewController() -> RegisterViewController {
        let controller = RegisterViewController(authService: authService, onBack: { [weak self] in
            self?.popViewController(animated: true)
        })
        controller.onRegistered = { [weak self] user in
            guard let self else { return }
            let profileSetup = ProfileSetupViewController(user: user, userRepository: self.userRepository, onBack: { [weak self] in
                self?.popViewController(animated: true)
            }, onCompleted: { [weak self] user in
                self?.onAuthenticated?(user)
            })
            self.pushViewController(profileSetup, animated: true)
        }
        return controller
    }
}
