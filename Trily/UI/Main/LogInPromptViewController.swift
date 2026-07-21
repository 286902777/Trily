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
    private let noteContainerView = UIView()
    private let noteLabel = UILabel()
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
        setupNote()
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

    private func setupNote() {
        noteContainerView.backgroundColor = UIColor(red: 0.96, green: 0.96, blue: 0.96, alpha: 1)
        noteContainerView.layer.cornerRadius = 18
        noteContainerView.layer.masksToBounds = true

        noteLabel.text = "To ensure the normal operation of the function, please log in to your account first."
        noteLabel.textColor = UIColor.black.withAlphaComponent(0.75)
        noteLabel.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        noteLabel.textAlignment = .center
        noteLabel.numberOfLines = 0

        cardView.addSubview(noteContainerView)
        noteContainerView.addSubview(noteLabel)

        noteContainerView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(18)
            make.top.equalToSuperview().offset(80)
            make.height.equalTo(136)
        }

        noteLabel.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(14)
            make.centerY.equalToSuperview()
        }
    }

    private func setupButtons() {
        configureButton(cancelButton, title: "Cancel", backgroundColor: UIColor(red: 0.94, green: 0.91, blue: 0.91, alpha: 1))
        configureButton(logInButton, title: "Log out", backgroundColor: UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1))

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
        logInButton.isEnabled = false
        showLoading(note: "Loading...")
        DispatchQueue.main.asyncAfter(deadline: .now() + Double.random(in: 1...2)) { [weak self] in
            guard let self else { return }

            hideLoading()
            logInButton.isEnabled = true
            ToastManager.shared.show(
                title: "Log out",
                note: "Please log out to continue.",
                in: view.window ?? view
            )

            let onLogIn = onLogIn
            dismiss(animated: true) {
                onLogIn?()
            }
        }
    }
}
