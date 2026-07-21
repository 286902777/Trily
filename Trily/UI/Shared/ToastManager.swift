import SnapKit
import UIKit

@MainActor
final class ToastManager {
    static let shared = ToastManager()

    private weak var currentToast: UIView?
    private var dismissWorkItem: DispatchWorkItem?

    private init() {}

    func show(
        title: String? = nil,
        note: String,
        in view: UIView,
        duration: TimeInterval = 2.2
    ) {
        dismissCurrentToast(animated: false)

        let toastView = makeToastView(title: title, note: note)
        view.addSubview(toastView)
        toastView.snp.makeConstraints { make in
            make.leading.greaterThanOrEqualTo(view.safeAreaLayoutGuide).offset(24)
            make.trailing.lessThanOrEqualTo(view.safeAreaLayoutGuide).offset(-24)
            make.centerX.equalToSuperview()
            make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-48)
            make.width.lessThanOrEqualTo(320)
        }

        toastView.alpha = 0
        toastView.transform = CGAffineTransform(translationX: 0, y: 16)
        currentToast = toastView

        UIView.animate(withDuration: 0.22, delay: 0, options: [.curveEaseOut, .beginFromCurrentState]) {
            toastView.alpha = 1
            toastView.transform = .identity
        }

        let workItem = DispatchWorkItem { [weak self, weak toastView] in
            Task { @MainActor in
                guard let self, let toastView else { return }
                self.dismiss(toastView, animated: true)
            }
        }
        dismissWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + duration, execute: workItem)
    }

    private func dismissCurrentToast(animated: Bool) {
        dismissWorkItem?.cancel()
        dismissWorkItem = nil

        guard let currentToast else { return }
        dismiss(currentToast, animated: animated)
    }

    private func dismiss(_ toastView: UIView, animated: Bool) {
        let cleanup = { [weak self, weak toastView] in
            guard let self, let toastView else { return }
            toastView.removeFromSuperview()
            if self.currentToast === toastView {
                self.currentToast = nil
            }
        }

        guard animated else {
            cleanup()
            return
        }

        UIView.animate(withDuration: 0.18, delay: 0, options: [.curveEaseIn, .beginFromCurrentState]) {
            toastView.alpha = 0
            toastView.transform = CGAffineTransform(translationX: 0, y: 12)
        } completion: { _ in
            cleanup()
        }
    }

    private func makeToastView(title: String?, note: String) -> UIView {
        let container = UIView()
        container.backgroundColor = UIColor.black.withAlphaComponent(0.82)
        container.layer.cornerRadius = 18
        container.layer.masksToBounds = true

        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.alignment = .fill
        stackView.spacing = 4

        if let title, !title.isEmpty {
            let titleLabel = UILabel()
            titleLabel.text = title
            titleLabel.font = .systemFont(ofSize: 14, weight: .semibold)
            titleLabel.textColor = .white
            titleLabel.textAlignment = .center
            titleLabel.numberOfLines = 0
            stackView.addArrangedSubview(titleLabel)
        }

        let noteLabel = UILabel()
        noteLabel.text = note
        noteLabel.font = .systemFont(ofSize: 14, weight: .medium)
        noteLabel.textColor = .white.withAlphaComponent(0.92)
        noteLabel.textAlignment = .center
        noteLabel.numberOfLines = 0
        stackView.addArrangedSubview(noteLabel)

        container.addSubview(stackView)
        stackView.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(UIEdgeInsets(top: 12, left: 16, bottom: 12, right: 16))
        }

        return container
    }
}

extension UIViewController {
    func showToast(title: String? = nil, note: String) {
        ToastManager.shared.show(title: title, note: note, in: view)
    }
}
