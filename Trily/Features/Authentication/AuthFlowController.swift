import UIKit

@MainActor
final class AuthFlowController: SwipeBackNavigationController {
    private let authService: AuthService
    private let memberRepository: MemberRepository

    var onAuthenticated: ((MemberRecord) -> Void)?

    init(authService: AuthService, memberRepository: MemberRepository) {
        self.authService = authService
        self.memberRepository = memberRepository
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setNavigationBarHidden(true, animated: false)

        if viewControllers.isEmpty {
            setViewControllers([makeAuthEntryViewController()], animated: false)
        }
    }

    private func makeAuthEntryViewController() -> TrilyAuthGatewayViewController {
        let controller = TrilyAuthGatewayViewController()
        controller.onEULA = { [weak self, weak controller] in
            guard let self, let controller else { return }
            self.pushViewController(self.makeEULAViewController(acceptingAgreementFor: controller), animated: true)
        }
        controller.onLogin = { [weak self, weak controller] in
            guard let self else { return }
            guard self.ensureEULAAccepted(for: controller) else { return }
            self.pushViewController(self.makeLoginViewController(), animated: true)
        }
        controller.onContinueAsGuest = { [weak self, weak controller] in
            guard let self else { return }
            guard self.ensureEULAAccepted(for: controller) else { return }
            do {
                let member = try self.authService.continueAsGuest()
                self.onAuthenticated?(member)
            } catch {
                controller?.showToast(title: "Unable to continue", note: "Please try again later.")
            }
        }
        controller.onRegister = { [weak self, weak controller] in
            guard let self else { return }
            guard self.ensureEULAAccepted(for: controller) else { return }
            self.pushViewController(self.makeRegisterViewController(), animated: true)
        }
        return controller
    }

    private func ensureEULAAccepted(for entryController: TrilyAuthGatewayViewController?) -> Bool {
        guard EULAAgreementStore.isAccepted else {
            guard let entryController else { return false }
            pushViewController(makeEULAViewController(acceptingAgreementFor: entryController), animated: true)
            return false
        }
        return true
    }

    private func makeEULAViewController(acceptingAgreementFor entryController: TrilyAuthGatewayViewController) -> EULAViewController {
        let controller = EULAViewController()
        controller.onBack = { [weak self] in
            self?.popViewController(animated: true)
        }
        controller.onAgree = { [weak self, weak entryController] in
            entryController?.acceptAgreements()
            self?.popViewController(animated: true)
        }
        return controller
    }

    private func makeLoginViewController() -> TrilySignInViewController {
        let controller = TrilySignInViewController(authService: authService)
        controller.onAuthenticated = { [weak self] member in
            self?.onAuthenticated?(member)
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
            self.pushViewController(TrilyPasswordResetViewController(authService: self.authService, onBack: { [weak self] in
                self?.popViewController(animated: true)
            }), animated: true)
        }
        return controller
    }

    private func makeRegisterViewController() -> TrilySignUpViewController {
        let controller = TrilySignUpViewController(authService: authService, onBack: { [weak self] in
            self?.popViewController(animated: true)
        })
        controller.onRegistered = { [weak self] member in
            guard let self else { return }
            let profileSetup = TrilyProfileOnboardingViewController(member: member, memberRepository: self.memberRepository, onBack: { [weak self] in
                self?.popViewController(animated: true)
            }, onCompleted: { [weak self] member in
                self?.onAuthenticated?(member)
            })
            self.pushViewController(profileSetup, animated: true)
        }
        return controller
    }
}
