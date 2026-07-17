import SnapKit
import UIKit

@MainActor
final class DeleteAccountConfirmViewController: UIViewController {
    var onSure: (() -> Void)?

    private let dimmingView = UIView()
    private let cardShadowView = UIView()
    private let cardView = UIView()
    private let backgroundImageView = UIImageView(image: UIImage(named: "re_bg"))
    private let logoImageView = UIImageView(image: UIImage(named: "delete_icon"))
    private let artImageView = UIImageView(image: UIImage(named: "re_icon"))
    private let sparkleLeftImageView = UIImageView(image: UIImage(named: "star_icon"))
    private let sparkleRightImageView = UIImageView(image: UIImage(named: "star_icon"))
    private let messageContainerView = UIView()
    private let messageLabel = UILabel()
    private let cancelButton = UIButton(type: .custom)
    private let sureButton = UIButton(type: .custom)

    override var preferredStatusBarStyle: UIStatusBarStyle {
        .lightContent
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
    }

    private func setupView() {
        view.backgroundColor = .clear
        setupDimmingView()
        setupCard()
        setupLogo()
        setupMessage()
        setupButtons()
    }

    private func setupDimmingView() {
        dimmingView.backgroundColor = UIColor.black.withAlphaComponent(0.78)
        dimmingView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(dismissSelf)))

        view.addSubview(dimmingView)
        dimmingView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    private func setupCard() {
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

        view.addSubview(cardShadowView)
        cardShadowView.addSubview(cardView)
        cardView.addSubview(backgroundImageView)
        cardShadowView.addSubview(artImageView)
        cardShadowView.addSubview(sparkleLeftImageView)
        cardShadowView.addSubview(sparkleRightImageView)

        cardShadowView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.equalTo(236)
            make.height.equalTo(442)
        }

        cardView.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8))
        }

        backgroundImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        artImageView.contentMode = .scaleAspectFit
        artImageView.snp.makeConstraints { make in
            make.trailing.equalTo(cardView).offset(10)
            make.top.equalTo(cardView).offset(-34)
            make.width.equalTo(112)
            make.height.equalTo(100)
        }

        sparkleLeftImageView.contentMode = .scaleAspectFit
        sparkleLeftImageView.snp.makeConstraints { make in
            make.leading.equalTo(cardView)
            make.top.equalTo(cardView).offset(-18)
            make.width.height.equalTo(42)
        }

        sparkleRightImageView.contentMode = .scaleAspectFit
        sparkleRightImageView.snp.makeConstraints { make in
            make.trailing.equalTo(cardView).offset(22)
            make.centerY.equalTo(cardView)
            make.width.height.equalTo(28)
        }
    }

    private func setupLogo() {
        logoImageView.contentMode = .scaleAspectFit

        cardView.addSubview(logoImageView)
        logoImageView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(18)
            make.top.equalToSuperview().offset(28)
            make.width.equalTo(88)
            make.height.equalTo(30)
        }
    }

    private func setupMessage() {
        messageContainerView.backgroundColor = UIColor(red: 0.96, green: 0.96, blue: 0.96, alpha: 0.5)
        messageContainerView.layer.cornerRadius = 18
        messageContainerView.layer.masksToBounds = true

        messageLabel.text = "Are you sure you want to delete the account? Once deleted, the account information cannot be recovered."
        messageLabel.textColor = UIColor.black.withAlphaComponent(0.75)
        messageLabel.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0

        cardView.addSubview(messageContainerView)
        messageContainerView.addSubview(messageLabel)

        messageContainerView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(18)
            make.top.equalToSuperview().offset(80)
            make.height.equalTo(184)
        }

        messageLabel.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(15)
            make.centerY.equalToSuperview()
        }
    }

    private func setupButtons() {
        configureButton(cancelButton, title: "Cancel", backgroundColor: UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1))
        configureButton(sureButton, title: "Sure", backgroundColor: UIColor(red: 0.94, green: 0.94, blue: 0.94, alpha: 1))

        cancelButton.addTarget(self, action: #selector(dismissSelf), for: .touchUpInside)
        sureButton.addTarget(self, action: #selector(confirmDelete), for: .touchUpInside)

        let stackView = UIStackView(arrangedSubviews: [cancelButton, sureButton])
        stackView.axis = .vertical
        stackView.alignment = .fill
        stackView.spacing = 22

        cardView.addSubview(stackView)
        stackView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(36)
            make.bottom.equalToSuperview().offset(-28)
        }

        [cancelButton, sureButton].forEach { button in
            button.snp.makeConstraints { make in
                make.height.equalTo(54)
            }
        }
    }

    private func configureButton(_ button: UIButton, title: String, backgroundColor: UIColor) {
        button.setTitle(title, for: .normal)
        button.setTitleColor(.black, for: .normal)
        button.titleLabel?.font = .monospacedSystemFont(ofSize: 20, weight: .bold)
        button.backgroundColor = backgroundColor
        button.layer.cornerRadius = 27
    }

    @objc private func dismissSelf() {
        dismiss(animated: true)
    }

    @objc private func confirmDelete() {
        let onSure = onSure
        dismiss(animated: true) {
            onSure?()
        }
    }
}
