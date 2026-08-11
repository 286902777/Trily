import UIKit

@MainActor
enum GuestAccessGuard {
    @discardableResult
    static func allow(
        session: AppSession?,
        presenting presenter: UIViewController,
        onLogIn: @escaping () -> Void
    ) -> Bool {
        guard session?.currentMember?.isGuest == true else {
            return true
        }

        guard presenter.presentedViewController == nil else {
            return false
        }

        let controller = TrilyAuthenticationPromptViewController()
        controller.onLogIn = onLogIn
        controller.modalPresentationStyle = .overFullScreen
        controller.modalTransitionStyle = .crossDissolve
        presenter.present(controller, animated: true)
        return false
    }
}
