import SnapKit
import UIKit

@MainActor
final class LogInPromptViewController: UIViewController {
    var onLogIn: (() -> Void)?

    private let dimmingView = UIView()
    private let cardShadowView = UIView()
    private let cardView = UIView()
    private let backgroundImageView = UIImageView(image: UIImage(named: "re_bg"))
    private let logoContainerView = UIImageView(image: UIImage(named: "log_in_icon"))
    private let artImageView = UIImageView(image: UIImage(named: "re_icon"))
    private let messageContainerView = UIView()
    private let messageLabel = UILabel()
    private let cancelButton = UIButton(type: .custom)
    private let logInButton = UIButton(type: .custom)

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

        artImageView.contentMode = .scaleAspectFit

        view.addSubview(cardShadowView)
        cardShadowView.addSubview(cardView)
        cardView.addSubview(backgroundImageView)
        cardShadowView.addSubview(artImageView)

        cardShadowView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.equalTo(236)
            make.height.equalTo(374)
        }

        cardView.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8))
        }

        backgroundImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        artImageView.snp.makeConstraints { make in
            make.trailing.equalTo(cardView).offset(10)
            make.top.equalTo(cardView).offset(-34)
            make.width.equalTo(112)
            make.height.equalTo(100)
        }
    }

    private func setupLogo() {
        logoContainerView.contentMode = .scaleAspectFit

        cardView.addSubview(logoContainerView)

        logoContainerView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(18)
            make.top.equalToSuperview().offset(28)
            make.width.equalTo(120)
            make.height.equalTo(30)
        }
    }

    private func setupMessage() {
        messageContainerView.backgroundColor = UIColor(red: 0.96, green: 0.96, blue: 0.96, alpha: 1)
        messageContainerView.layer.cornerRadius = 18
        messageContainerView.layer.masksToBounds = true

        messageLabel.text = "To ensure the\nnormal operation of\nthe function,\nplease log in to\nyour account first."
        messageLabel.textColor = UIColor.black.withAlphaComponent(0.75)
        messageLabel.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0

        cardView.addSubview(messageContainerView)
        messageContainerView.addSubview(messageLabel)

        messageContainerView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(18)
            make.top.equalToSuperview().offset(92)
            make.height.equalTo(148)
        }

        messageLabel.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(14)
            make.centerY.equalToSuperview()
        }
    }

    private func setupButtons() {
        configureButton(cancelButton, title: "Cancel", backgroundColor: UIColor(red: 0.94, green: 0.91, blue: 0.91, alpha: 1))
        configureButton(logInButton, title: "Log in", backgroundColor: UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1))

        cancelButton.addTarget(self, action: #selector(dismissSelf), for: .touchUpInside)
        logInButton.addTarget(self, action: #selector(confirmLogIn), for: .touchUpInside)

        let stackView = UIStackView(arrangedSubviews: [cancelButton, logInButton])
        stackView.axis = .vertical
        stackView.alignment = .fill
        stackView.spacing = 12

        cardView.addSubview(stackView)
        stackView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(36)
            make.bottom.equalToSuperview().offset(-20)
        }

        [cancelButton, logInButton].forEach { button in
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

    @objc private func dismissSelf() {
        dismiss(animated: true)
    }

    @objc private func confirmLogIn() {
        let onLogIn = onLogIn
        dismiss(animated: true) {
            onLogIn?()
        }
    }
}
