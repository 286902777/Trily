import SnapKit
import UIKit

@MainActor
final class LoadingManager {
    static let shared = LoadingManager()

    private weak var currentOverlay: UIView?

    private init() {}

    func show(note: String? = nil, in view: UIView, blocksInteraction: Bool = true) {
        hide(animated: false)

        let overlayView = LoadingOverlayView(note: note)
        overlayView.isUserInteractionEnabled = blocksInteraction
        view.addSubview(overlayView)
        overlayView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        overlayView.alpha = 0
        currentOverlay = overlayView

        UIView.animate(withDuration: 0.18, delay: 0, options: [.curveEaseOut, .beginFromCurrentState]) {
            overlayView.alpha = 1
        }
    }

    func hide(animated: Bool = true) {
        guard let overlayView = currentOverlay else { return }

        let cleanup = { [weak self, weak overlayView] in
            guard let self, let overlayView else { return }
            overlayView.removeFromSuperview()
            if self.currentOverlay === overlayView {
                self.currentOverlay = nil
            }
        }

        guard animated else {
            cleanup()
            return
        }

        UIView.animate(withDuration: 0.16, delay: 0, options: [.curveEaseIn, .beginFromCurrentState]) {
            overlayView.alpha = 0
        } completion: { _ in
            cleanup()
        }
    }
}

@MainActor
private final class LoadingOverlayView: UIView {
    private let contentView = UIView()
    private let activityIndicator = UIActivityIndicatorView(style: .large)
    private let noteLabel = UILabel()

    init(note: String?) {
        super.init(frame: .zero)
        setupView(note: note)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupView(note: String?) {
        backgroundColor = UIColor.black.withAlphaComponent(0.18)
        accessibilityViewIsModal = true
        accessibilityLabel = note ?? "Loading"

        contentView.backgroundColor = UIColor.secondarySystemBackground.withAlphaComponent(0.96)
        contentView.layer.cornerRadius = 16
        contentView.layer.shadowColor = UIColor.black.cgColor
        contentView.layer.shadowOpacity = 0.12
        contentView.layer.shadowRadius = 14
        contentView.layer.shadowOffset = CGSize(width: 0, height: 8)

        activityIndicator.color = .label
        activityIndicator.startAnimating()

        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.alignment = .center
        stackView.spacing = 12
        stackView.addArrangedSubview(activityIndicator)

        if let note, !note.isEmpty {
            noteLabel.text = note
            noteLabel.font = .systemFont(ofSize: 15, weight: .medium)
            noteLabel.textColor = .label
            noteLabel.numberOfLines = 0
            noteLabel.textAlignment = .center
            stackView.addArrangedSubview(noteLabel)
        }

        addSubview(contentView)
        contentView.addSubview(stackView)

        contentView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.leading.greaterThanOrEqualTo(safeAreaLayoutGuide).offset(32)
            make.trailing.lessThanOrEqualTo(safeAreaLayoutGuide).offset(-32)
            make.width.greaterThanOrEqualTo(88)
            make.height.greaterThanOrEqualTo(88)
        }

        stackView.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(UIEdgeInsets(top: 22, left: 24, bottom: 22, right: 24))
        }
    }
}

extension UIViewController {
    func showLoading(note: String? = nil, blocksInteraction: Bool = true) {
        LoadingManager.shared.show(note: note, in: view, blocksInteraction: blocksInteraction)
    }

    func hideLoading(animated: Bool = true) {
        LoadingManager.shared.hide(animated: animated)
    }

    func performLoadingOperation(
        note: String,
        operation: @escaping () -> Void
    ) {
        showLoading(note: note)
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            operation()
            self.hideLoading()
        }
    }
}
