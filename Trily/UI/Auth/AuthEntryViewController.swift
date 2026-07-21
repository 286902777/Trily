import SnapKit
import UIKit

@MainActor
final class AuthEntryViewController: UIViewController {
    private enum PolicyPage {
        case memberAgreement
        case privacyPolicy

        var title: String {
            switch self {
            case .memberAgreement: "User Agreement"
            case .privacyPolicy: "Privacy Policy"
            }
        }

        var url: URL {
            switch self {
            case .memberAgreement: URL(string: "https://sites.google.com/view/trily/members")!
            case .privacyPolicy: URL(string: "https://sites.google.com/view/trily/private")!
            }
        }
    }

    var onLogin: (() -> Void)?
    var onContinueAsGuest: (() -> Void)?
    var onRegister: (() -> Void)?
    var onEULA: (() -> Void)?

    private let backgroundImageView = UIImageView(image: UIImage(named: "s_bg"))
    private let logoView = UIImageView(image: UIImage(named: "logo_top"))
    private let eulaButton = UIButton(type: .custom)
    private let loginButton = UIButton(type: .custom)
    private let newMemberButton = UIButton(type: .custom)
    private let signUpButton = UIButton(type: .custom)
    private let agreementButton = UIButton(type: .custom)
    private let agreementLabel = UILabel()
    private var hasAgreed = true

    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
        updateAgreementButton()
    }

    private func setupView() {
        view.backgroundColor = .white
        setupBackground()
        setupLogo()
        setupTopActions()
        let agreementStack = setupAgreement()
        setupPrimaryActions(above: agreementStack)
    }

    private func setupBackground() {
        backgroundImageView.contentMode = .scaleAspectFill
        backgroundImageView.clipsToBounds = true

        view.addSubview(backgroundImageView)
        backgroundImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    private func setupLogo() {
        logoView.contentMode = .scaleAspectFit
        logoView.clipsToBounds = true
        logoView.layer.cornerRadius = 18

        view.addSubview(logoView)
        logoView.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.top.equalTo(view.safeAreaLayoutGuide).offset(16)
            make.width.height.equalTo(70)
        }
    }

    private func setupTopActions() {
        eulaButton.setTitle("EULA", for: .normal)
        eulaButton.setTitleColor(UIColor(red: 0.39, green: 0.22, blue: 0.19, alpha: 1), for: .normal)
        eulaButton.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        eulaButton.backgroundColor = UIColor.white
        eulaButton.layer.cornerRadius = 10
        eulaButton.addTarget(self, action: #selector(handleEULA), for: .touchUpInside)

        view.addSubview(eulaButton)
        eulaButton.snp.makeConstraints { make in
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-20)
            make.centerY.equalTo(logoView)
            make.width.equalTo(60)
            make.height.equalTo(32)
        }
    }

    @discardableResult
    private func setupAgreement() -> UIStackView {
        agreementButton.addTarget(self, action: #selector(toggleAgreement), for: .touchUpInside)

        agreementLabel.attributedText = agreementText()
        agreementLabel.numberOfLines = 0
        agreementLabel.lineBreakMode = .byWordWrapping
        agreementLabel.isUserInteractionEnabled = true
        agreementLabel.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(openPolicyPage(_:))))

        let agreementStack = UIStackView(arrangedSubviews: [agreementButton, agreementLabel])
        agreementStack.axis = .horizontal
        agreementStack.alignment = .top
        agreementStack.spacing = 8

        view.addSubview(agreementStack)
        agreementStack.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(24)
            make.trailing.lessThanOrEqualTo(view.safeAreaLayoutGuide).offset(-24)
            make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-10)
        }

        agreementButton.snp.makeConstraints { make in
            make.width.height.equalTo(20)
        }

        return agreementStack
    }

    private func setupPrimaryActions(above agreementStack: UIStackView) {
        configureActionButton(
            loginButton,
            title: "Login by email",
            backgroundColor: UIColor(red: 0.70, green: 0.58, blue: 1.0, alpha: 1)
        )
        configureActionButton(
            newMemberButton,
            title: "I'm new",
            backgroundColor: UIColor(red: 0.92, green: 0.69, blue: 0.96, alpha: 1)
        )

        loginButton.addTarget(self, action: #selector(handleLogin), for: .touchUpInside)
        newMemberButton.addTarget(self, action: #selector(handleContinueAsGuest), for: .touchUpInside)

        let promptLabel = UILabel()
        promptLabel.text = "Don't have an account?"
        promptLabel.font = .monospacedSystemFont(ofSize: 13, weight: .regular)
        promptLabel.textColor = UIColor(red: 0.25, green: 0.23, blue: 0.23, alpha: 1)

        signUpButton.setAttributedTitle(
            NSAttributedString(
                string: "Sign up",
                attributes: [
                    .font: UIFont.monospacedSystemFont(ofSize: 13, weight: .regular),
                    .foregroundColor: UIColor.black,
                    .underlineStyle: NSUnderlineStyle.single.rawValue
                ]
            ),
            for: .normal
        )
        signUpButton.addTarget(self, action: #selector(handleRegister), for: .touchUpInside)

        let signUpStack = UIStackView(arrangedSubviews: [promptLabel, signUpButton])
        signUpStack.axis = .horizontal
        signUpStack.alignment = .center
        signUpStack.spacing = 4

        let actionStack = UIStackView(arrangedSubviews: [loginButton, newMemberButton, signUpStack])
        actionStack.axis = .vertical
        actionStack.alignment = .center
        actionStack.spacing = 22

        view.addSubview(actionStack)
        actionStack.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.leading.greaterThanOrEqualTo(view.safeAreaLayoutGuide).offset(24)
            make.trailing.lessThanOrEqualTo(view.safeAreaLayoutGuide).offset(-24)
            make.top.greaterThanOrEqualTo(logoView.snp.bottom).offset(120)
            make.bottom.lessThanOrEqualTo(agreementStack.snp.top).offset(-44)
            make.bottom.equalTo(agreementStack.snp.top).offset(-64).priority(.high)
        }

        [loginButton, newMemberButton].forEach { button in
            button.snp.makeConstraints { make in
                make.width.equalTo(230)
                make.height.equalTo(60)
            }
        }
    }

    private func configureActionButton(_ button: UIButton, title: String, backgroundColor: UIColor) {
        button.setTitle(title, for: .normal)
        button.setTitleColor(.black, for: .normal)
        button.titleLabel?.font = .monospacedSystemFont(ofSize: 20, weight: .bold)
        button.backgroundColor = backgroundColor
        button.layer.cornerRadius = 30
        button.layer.borderWidth = 1
        button.layer.borderColor = UIColor.white.withAlphaComponent(0.65).cgColor
        button.layer.shadowColor = backgroundColor.cgColor
        button.layer.shadowOpacity = 0.38
        button.layer.shadowOffset = CGSize(width: 0, height: 2)
        button.layer.shadowRadius = 4
    }

    private func agreementText() -> NSAttributedString {
        let text = "Agree with User Agreement and Privacy Policy"
        let attributed = NSMutableAttributedString(
            string: text,
            attributes: [
                .font: UIFont.monospacedSystemFont(ofSize: 13, weight: .regular),
                .foregroundColor: UIColor.black
            ]
        )
        for linkText in ["User Agreement", "Privacy Policy"] {
            let range = (text as NSString).range(of: linkText)
            guard range.location != NSNotFound else { continue }
            attributed.addAttributes(
                [
                    .underlineStyle: NSUnderlineStyle.single.rawValue,
                    .underlineColor: UIColor.black,
                    .foregroundColor: UIColor.black
                ],
                range: range
            )
        }
        return attributed
    }

    private func updateAgreementButton() {
        let imageName = hasAgreed ? "checkmark.circle.fill" : "circle"
        agreementButton.setImage(UIImage(systemName: imageName), for: .normal)
        agreementButton.tintColor = .black
    }

    private func continueIfAgreed(_ action: () -> Void) {
        guard hasAgreed else {
            showToast(title: "Agreement required", note: "Please agree to the Member Agreement and Privacy Policy before continuing.")
            return
        }
        action()
    }

    @objc private func handleLogin() {
        continueIfAgreed { onLogin?() }
    }

    @objc private func handleContinueAsGuest() {
        continueIfAgreed { [weak self] in
            self?.performLoadingOperation(note: "Loading...") { [weak self] in
                self?.onContinueAsGuest?()
            }
        }
    }

    @objc private func handleRegister() {
        continueIfAgreed { onRegister?() }
    }

    @objc private func toggleAgreement() {
        hasAgreed.toggle()
        updateAgreementButton()
    }

    func acceptAgreements() {
        hasAgreed = true
        updateAgreementButton()
    }

    @objc private func handleEULA() {
        onEULA?()
    }

    @objc private func openPolicyPage(_ gesture: UITapGestureRecognizer) {
        guard let characterIndex = agreementCharacterIndex(at: gesture.location(in: agreementLabel)) else {
            return
        }

        let text = agreementLabel.attributedText?.string ?? ""
        let memberRange = (text as NSString).range(of: "User Agreement")
        let privacyRange = (text as NSString).range(of: "Privacy Policy")

        if NSLocationInRange(characterIndex, memberRange) {
            pushPolicyPage(.memberAgreement)
        } else if NSLocationInRange(characterIndex, privacyRange) {
            pushPolicyPage(.privacyPolicy)
        }
    }

    private func pushPolicyPage(_ page: PolicyPage) {
        let controller = WebViewController(title: page.title, url: page.url)
        controller.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(controller, animated: true)
    }

    private func agreementCharacterIndex(at point: CGPoint) -> Int? {
        guard let attributedText = agreementLabel.attributedText, agreementLabel.bounds.contains(point) else {
            return nil
        }

        let textStorage = NSTextStorage(attributedString: attributedText)
        let layoutManager = NSLayoutManager()
        let textContainer = NSTextContainer(size: agreementLabel.bounds.size)
        textContainer.lineFragmentPadding = 0
        textContainer.maximumNumberOfLines = agreementLabel.numberOfLines
        textContainer.lineBreakMode = agreementLabel.lineBreakMode
        layoutManager.addTextContainer(textContainer)
        textStorage.addLayoutManager(layoutManager)

        let usedRect = layoutManager.usedRect(for: textContainer)
        let textPoint = CGPoint(
            x: point.x - usedRect.minX,
            y: point.y - (agreementLabel.bounds.height - usedRect.height) / 2
        )
        guard usedRect.contains(textPoint) else { return nil }
        return layoutManager.characterIndex(
            for: textPoint,
            in: textContainer,
            fractionOfDistanceBetweenInsertionPoints: nil
        )
    }
}
