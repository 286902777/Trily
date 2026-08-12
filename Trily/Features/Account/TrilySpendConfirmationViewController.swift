import SnapKit
import UIKit

@MainActor
final class TrilySpendConfirmationViewController: UIViewController {
    var onConfirm: (() -> Void)?
    var onCancel: (() -> Void)?

    private let dimmingView = UIView()
    private let cardShadowView = UIView()
    private let cardView = UIView()
    private let backgroundImageView = UIImageView(image: UIImage(named: "re_bg"))
    private let titleImageView = UIImageView(image: UIImage(named: "trily_spend_confirmation_title"))
    private let artImageView = UIImageView(image: UIImage(named: "c_top_icon"))
    private let messageContainerView = UIView()
    private let messageLabel = UILabel()
    private let cancelButton = UIButton(type: .custom)
    private let confirmButton = UIButton(type: .custom)

    override var preferredStatusBarStyle: UIStatusBarStyle {
        .lightContent
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
    }

    private func setupView() {
        view.backgroundColor = .clear

        dimmingView.backgroundColor = UIColor.black.withAlphaComponent(0.78)
        dimmingView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(cancel)))

        cardShadowView.backgroundColor = UIColor.white.withAlphaComponent(0.28)
        cardShadowView.layer.cornerRadius = 19
        cardShadowView.layer.shadowColor = UIColor.white.cgColor
        cardShadowView.layer.shadowOpacity = 0.16
        cardShadowView.layer.shadowOffset = .zero
        cardShadowView.layer.shadowRadius = 10

        cardView.backgroundColor = .clear
        cardView.layer.cornerRadius = 16
        cardView.layer.masksToBounds = true

        backgroundImageView.contentMode = .scaleAspectFill
        backgroundImageView.clipsToBounds = true
        titleImageView.contentMode = .scaleAspectFit
        artImageView.contentMode = .scaleAspectFit

        messageContainerView.backgroundColor = UIColor(red: 0.96, green: 0.96, blue: 0.96, alpha: 1)
        messageContainerView.layer.cornerRadius = 18
        messageContainerView.layer.masksToBounds = true

        messageLabel.text = "This action will cost \(TrilyCreditCost.standard) diamonds.\nWould you like to proceed?"
        messageLabel.textColor = UIColor.black.withAlphaComponent(0.75)
        messageLabel.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0

        configureButton(
            cancelButton,
            title: "Cancel",
            backgroundColor: UIColor(red: 0.94, green: 0.91, blue: 0.91, alpha: 1)
        )
        configureButton(
            confirmButton,
            title: "Confirm",
            backgroundColor: UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1)
        )
        cancelButton.addTarget(self, action: #selector(cancel), for: .touchUpInside)
        confirmButton.addTarget(self, action: #selector(confirm), for: .touchUpInside)

        let buttonStackView = UIStackView(arrangedSubviews: [cancelButton, confirmButton])
        buttonStackView.axis = .vertical
        buttonStackView.spacing = 10

        view.addSubview(dimmingView)
        view.addSubview(cardShadowView)
        cardShadowView.addSubview(cardView)
        cardView.addSubview(backgroundImageView)
        cardView.addSubview(titleImageView)
        cardShadowView.addSubview(artImageView)
        cardView.addSubview(messageContainerView)
        messageContainerView.addSubview(messageLabel)
        cardView.addSubview(buttonStackView)

        dimmingView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        cardShadowView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.equalTo(236)
            make.height.equalTo(352)
        }
        cardView.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(8)
        }
        backgroundImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        titleImageView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(10)
            make.top.equalToSuperview().offset(18)
            make.width.equalTo(132)
            make.height.equalTo(49)
        }
        artImageView.snp.makeConstraints { make in
            make.trailing.equalTo(cardView).offset(10)
            make.top.equalTo(cardView).offset(-30)
            make.width.equalTo(91)
            make.height.equalTo(95)
        }
        messageContainerView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(18)
            make.top.equalToSuperview().offset(76)
            make.height.equalTo(124)
        }
        messageLabel.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(12)
            make.centerY.equalToSuperview()
        }
        buttonStackView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(30)
            make.top.equalTo(messageContainerView.snp.bottom).offset(16)
        }
        [cancelButton, confirmButton].forEach { button in
            button.snp.makeConstraints { make in
                make.height.equalTo(48)
            }
        }
    }

    private func configureButton(_ button: UIButton, title: String, backgroundColor: UIColor) {
        button.setTitle(title, for: .normal)
        button.setTitleColor(.black, for: .normal)
        button.titleLabel?.font = .monospacedSystemFont(ofSize: 16, weight: .bold)
        button.backgroundColor = backgroundColor
        button.layer.cornerRadius = 24
    }

    @objc private func cancel() {
        let onCancel = onCancel
        dismiss(animated: true) {
            onCancel?()
        }
    }

    @objc private func confirm() {
        confirmButton.isEnabled = false
        cancelButton.isEnabled = false
        let onConfirm = onConfirm
        dismiss(animated: true) {
            onConfirm?()
        }
    }
}
