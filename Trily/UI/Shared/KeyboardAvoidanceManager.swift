import SnapKit
import UIKit

@MainActor
final class KeyboardAvoidanceManager: NSObject {
    private weak var hostView: UIView?
    private let bottomConstraint: Constraint
    private let restingOffset: CGFloat
    private let keyboardSpacing: CGFloat

    init(
        hostView: UIView,
        bottomConstraint: Constraint,
        restingOffset: CGFloat,
        keyboardSpacing: CGFloat = 12
    ) {
        self.hostView = hostView
        self.bottomConstraint = bottomConstraint
        self.restingOffset = restingOffset
        self.keyboardSpacing = keyboardSpacing
        super.init()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillChangeFrame(_:)),
            name: UIResponder.keyboardWillChangeFrameNotification,
            object: nil
        )
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    @objc private func keyboardWillChangeFrame(_ notification: Notification) {
        guard let hostView,
              hostView.window != nil,
              let keyboardScreenFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else {
            return
        }

        let keyboardFrame = hostView.convert(keyboardScreenFrame, from: nil)
        let safeAreaBottom = hostView.safeAreaLayoutGuide.layoutFrame.maxY
        let keyboardOverlap = max(0, safeAreaBottom - keyboardFrame.minY)
        let keyboardIsVisible = keyboardOverlap > 0 && keyboardFrame.intersects(hostView.bounds)
        let offset = keyboardIsVisible ? -(keyboardOverlap + keyboardSpacing) : restingOffset
        bottomConstraint.update(offset: offset)

        let duration = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? TimeInterval ?? 0.25
        let curveValue = notification.userInfo?[UIResponder.keyboardAnimationCurveUserInfoKey] as? UInt
            ?? UInt(UIView.AnimationCurve.easeInOut.rawValue)
        let options = UIView.AnimationOptions(rawValue: curveValue << 16)
            .union([.beginFromCurrentState, .allowUserInteraction])

        UIView.animate(withDuration: duration, delay: 0, options: options) {
            hostView.layoutIfNeeded()
        }
    }
}
