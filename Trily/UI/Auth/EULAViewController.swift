import SnapKit
import UIKit

@MainActor
final class EULAViewController: UIViewController {
    var onBack: (() -> Void)?
    var onCancel: (() -> Void)?
    var onAgree: (() -> Void)?

    private let backgroundImageView = UIImageView(image: UIImage(named: "c_bg"))
    private let backButton = UIButton(type: .system)
    private let cardView = UIView()
    private let cardBackgroundImageView = UIImageView(image: UIImage(named: "eula_bg"))
    private let titleImageView = UIImageView(image: UIImage(named: "eula"))
    private let bodyScrollView = UIScrollView()
    private let bodyLabel = UILabel()
    private let termsButton = UIButton(type: .system)
    private let privacyButton = UIButton(type: .system)
    private let cancelButton = UIButton(type: .system)
    private let agreeButton = UIButton(type: .system)

    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
    }

    private func setupView() {
        view.backgroundColor = .black
        setupBackground()
        setupBackButton()
        setupCard()
        setupHeader()
        setupActions()
        setupLinks()
        setupBody()
    }

    private func setupBackground() {
        backgroundImageView.contentMode = .scaleAspectFill
        backgroundImageView.clipsToBounds = true

        view.addSubview(backgroundImageView)
        backgroundImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    private func setupBackButton() {
        backButton.setImage(UIImage(systemName: "arrow.left"), for: .normal)
        backButton.tintColor = .white
        backButton.backgroundColor = UIColor.white.withAlphaComponent(0.26)
        backButton.layer.cornerRadius = 20
        backButton.layer.borderWidth = 1
        backButton.layer.borderColor = UIColor.white.withAlphaComponent(0.22).cgColor
        backButton.addTarget(self, action: #selector(handleBack), for: .touchUpInside)

        view.addSubview(backButton)
        backButton.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.top.equalTo(view.safeAreaLayoutGuide).offset(9)
            make.width.height.equalTo(40)
        }
    }

    private func setupCard() {
        cardView.clipsToBounds = false
        cardView.layer.shadowColor = UIColor.black.cgColor
        cardView.layer.shadowOpacity = 0.34
        cardView.layer.shadowOffset = CGSize(width: 0, height: 8)
        cardView.layer.shadowRadius = 14

        cardBackgroundImageView.contentMode = .scaleToFill
        cardBackgroundImageView.clipsToBounds = true

        view.addSubview(cardView)
        cardView.addSubview(cardBackgroundImageView)

        cardView.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-20)
            make.top.greaterThanOrEqualTo(backButton.snp.bottom).offset(16)
            make.top.equalTo(view.safeAreaLayoutGuide).offset(66).priority(.high)
            make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-17)
            make.height.lessThanOrEqualTo(659)
        }

        cardBackgroundImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    private func setupHeader() {
        titleImageView.contentMode = .scaleAspectFit

        cardView.addSubview(titleImageView)
        titleImageView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(26)
            make.top.equalToSuperview().offset(24)
            make.width.equalTo(75)
            make.height.equalTo(35)
        }
    }

    private func setupBody() {
        bodyScrollView.showsVerticalScrollIndicator = false
        bodyScrollView.alwaysBounceVertical = false

        bodyLabel.text = eulaBodyText
        bodyLabel.numberOfLines = 0
        bodyLabel.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        bodyLabel.textColor = UIColor(red: 0.18, green: 0.18, blue: 0.18, alpha: 1)
        bodyLabel.lineBreakMode = .byWordWrapping

        cardView.addSubview(bodyScrollView)
        bodyScrollView.addSubview(bodyLabel)

        bodyScrollView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(32)
            make.trailing.equalToSuperview().offset(-32)
            make.top.equalTo(titleImageView.snp.bottom).offset(28)
            make.bottom.equalTo(termsButton.snp.top).offset(-22)
        }

        bodyLabel.snp.makeConstraints { make in
            make.edges.equalTo(bodyScrollView.contentLayoutGuide)
            make.width.equalTo(bodyScrollView.frameLayoutGuide)
        }
    }

    private func setupLinks() {
        configureLinkButton(termsButton, title: "Terms of Use")
        configureLinkButton(privacyButton, title: "Privacy Policy")
        termsButton.addTarget(self, action: #selector(showTermsNotice), for: .touchUpInside)
        privacyButton.addTarget(self, action: #selector(showPrivacyNotice), for: .touchUpInside)

        let linkStack = UIStackView(arrangedSubviews: [termsButton, privacyButton])
        linkStack.axis = .horizontal
        linkStack.alignment = .center
        linkStack.distribution = .equalSpacing

        cardView.addSubview(linkStack)
        linkStack.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(40)
            make.trailing.equalToSuperview().offset(-40)
            make.bottom.equalTo(cancelButton.snp.top).offset(-22)
            make.height.equalTo(24)
        }
    }

    private func setupActions() {
        configureActionButton(cancelButton, title: "Cancel", backgroundColor: .black, titleColor: .white)
        configureActionButton(
            agreeButton,
            title: "I agree",
            backgroundColor: UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1),
            titleColor: .black
        )

        cancelButton.addTarget(self, action: #selector(handleCancel), for: .touchUpInside)
        agreeButton.addTarget(self, action: #selector(handleAgree), for: .touchUpInside)

        let buttonStack = UIStackView(arrangedSubviews: [cancelButton, agreeButton])
        buttonStack.axis = .horizontal
        buttonStack.alignment = .center
        buttonStack.distribution = .equalSpacing

        cardView.addSubview(buttonStack)
        buttonStack.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(35)
            make.trailing.equalToSuperview().offset(-35)
            make.bottom.equalToSuperview().offset(-49)
            make.height.equalTo(40)
        }

        [cancelButton, agreeButton].forEach { button in
            button.snp.makeConstraints { make in
                make.width.equalTo(120)
                make.height.equalTo(40)
            }
        }
    }

    private func configureLinkButton(_ button: UIButton, title: String) {
        button.setAttributedTitle(
            NSAttributedString(
                string: title,
                attributes: [
                    .font: UIFont.monospacedSystemFont(ofSize: 14, weight: .regular),
                    .foregroundColor: UIColor(red: 0.18, green: 0.18, blue: 0.18, alpha: 1),
                    .underlineStyle: NSUnderlineStyle.single.rawValue
                ]
            ),
            for: .normal
        )
    }

    private func configureActionButton(
        _ button: UIButton,
        title: String,
        backgroundColor: UIColor,
        titleColor: UIColor
    ) {
        button.setTitle(title, for: .normal)
        button.setTitleColor(titleColor, for: .normal)
        button.titleLabel?.font = .monospacedSystemFont(ofSize: 16, weight: .bold)
        button.backgroundColor = backgroundColor
        button.layer.cornerRadius = 20
        button.layer.masksToBounds = true
    }

    @objc private func handleBack() {
        onBack?()
    }

    @objc private func handleCancel() {
        onCancel?()
    }

    @objc private func handleAgree() {
        onAgree?()
    }

    @objc private func showTermsNotice() {
        showToast(title: "Terms of Use", message: "The Terms of Use page will be added later.")
    }

    @objc private func showPrivacyNotice() {
        showToast(title: "Privacy Policy", message: "The Privacy Policy page will be added later.")
    }
}

private let eulaBodyText = """
Welcome to Trily! To make a better place,the following content is not allowed in the app in particular.

1. Any content about child harm,pornography related detrimental to children.
2. Fake and harmful messages about recent or current events.
3. Any violence,bullying content, publicly promotes pornography and other content.

If we find any content including and not limited to the above violations your content will be deleted and account will be banned.By clicking the above button,you agree to the Terms of Use and Privacy Policy.
"""
