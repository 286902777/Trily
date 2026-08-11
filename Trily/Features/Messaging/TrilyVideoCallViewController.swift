import SnapKit
import UIKit

@MainActor
final class TrilyVideoCallViewController: UIViewController {
    private let contactName: String
    private let avatarImageName: String
    private let session: AppSession?
    private let onLogIn: () -> Void

    private let gradientView = VideoCallGradientView()
    private let navigationBar = AppNavigationBar()
    private let moreButton = UIButton(type: .custom)
    private let avatarHaloView = UIView()
    private let avatarImageView = UIImageView()
    private let callPanelView = UIView()
    private let nameLabel = UILabel()
    private let stateLabel = UILabel()
    private let hangUpButton = UIButton(type: .custom)

    init(
        contactName: String = "Apien",
        avatarImageName: String = "trily_page_background",
        session: AppSession? = nil,
        onLogIn: @escaping () -> Void = {}
    ) {
        self.contactName = contactName
        self.avatarImageName = avatarImageName
        self.session = session
        self.onLogIn = onLogIn
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override var preferredStatusBarStyle: UIStatusBarStyle {
        .lightContent
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
    }

    private func setupView() {
        view.backgroundColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1)
        setupGradient()
        setupNavigation()
        setupAvatar()
        setupCallPanel()
    }

    private func setupGradient() {
        view.addSubview(gradientView)
        gradientView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    private func setupNavigation() {
        navigationBar.configure(
            title: "",
            showsBackButton: true,
            style: .darkTitle,
            onBack: { [weak self] in
                self?.navigationController?.popViewController(animated: true)
            }
        )
        navigationBar.alpha = 0.72

        moreButton.setImage(UIImage(named: "artboard_04")?.withRenderingMode(.alwaysOriginal), for: .normal)
        moreButton.backgroundColor = UIColor.white.withAlphaComponent(0.18)
        moreButton.layer.cornerRadius = 20
        moreButton.layer.borderWidth = 1
        moreButton.layer.borderColor = UIColor.white.withAlphaComponent(0.14).cgColor
        moreButton.addTarget(self, action: #selector(showMore), for: .touchUpInside)

        view.addSubview(navigationBar)
        view.addSubview(moreButton)

        navigationBar.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.top.equalTo(view.safeAreaLayoutGuide).offset(12)
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-20)
        }

        moreButton.snp.makeConstraints { make in
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-20)
            make.centerY.equalTo(navigationBar)
            make.width.height.equalTo(40)
        }
    }

    private func setupAvatar() {
        avatarHaloView.backgroundColor = UIColor.white.withAlphaComponent(0.30)
        avatarHaloView.layer.cornerRadius = 40
        avatarHaloView.layer.masksToBounds = true

        avatarImageView.image = UIImage(named: avatarImageName) ?? UIImage(named: "home_avatar")
        avatarImageView.contentMode = .scaleAspectFill
        avatarImageView.clipsToBounds = true
        avatarImageView.layer.cornerRadius = 34
        avatarImageView.layer.borderWidth = 3
        avatarImageView.layer.borderColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1).cgColor

        view.addSubview(avatarHaloView)
        avatarHaloView.addSubview(avatarImageView)

        avatarHaloView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.centerY.equalToSuperview().offset(-30)
            make.width.height.equalTo(166)
        }

        avatarImageView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.height.equalTo(144)
        }
    }

    private func setupCallPanel() {
        callPanelView.backgroundColor = .white
        callPanelView.layer.cornerRadius = 40
        callPanelView.layer.masksToBounds = true

        nameLabel.text = contactName
        nameLabel.font = .monospacedSystemFont(ofSize: 20, weight: .bold)
        nameLabel.textColor = .black
        nameLabel.adjustsFontSizeToFitWidth = true
        nameLabel.minimumScaleFactor = 0.72

        stateLabel.text = "Calling..."
        stateLabel.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        stateLabel.textColor = .black

        hangUpButton.setImage(UIImage(named: "group_04")?.withRenderingMode(.alwaysOriginal), for: .normal)
        hangUpButton.imageView?.contentMode = .scaleAspectFit
        hangUpButton.addTarget(self, action: #selector(endCall), for: .touchUpInside)

        view.addSubview(callPanelView)
        callPanelView.addSubview(nameLabel)
        callPanelView.addSubview(stateLabel)
        callPanelView.addSubview(hangUpButton)

        callPanelView.snp.makeConstraints { make in
            make.leading.trailing.equalTo(view.safeAreaLayoutGuide).inset(28)
            make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-62)
            make.height.equalTo(80)
        }

        nameLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(25)
            make.trailing.lessThanOrEqualTo(hangUpButton.snp.leading).offset(-20)
            make.top.equalToSuperview().offset(20)
        }

        stateLabel.snp.makeConstraints { make in
            make.leading.equalTo(nameLabel)
            make.trailing.lessThanOrEqualTo(hangUpButton.snp.leading).offset(-20)
            make.top.equalTo(nameLabel.snp.bottom).offset(10)
        }

        hangUpButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-18)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(60)
        }
    }

    @objc private func showMore() {
        guard GuestAccessGuard.allow(
            session: session,
            presenting: self,
            onLogIn: onLogIn
        ) else { return }

        showToast(title: "Call", note: "More actions will be added later.")
    }

    @objc private func endCall() {
        navigationController?.popViewController(animated: true)
    }
}

private final class VideoCallGradientView: UIView {
    override class var layerClass: AnyClass {
        CAGradientLayer.self
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupGradient()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupGradient() {
        guard let gradientLayer = layer as? CAGradientLayer else { return }
        gradientLayer.colors = [
            UIColor(red: 0.90, green: 0.60, blue: 0.98, alpha: 1).cgColor,
            UIColor(red: 0.95, green: 0.83, blue: 0.72, alpha: 1).cgColor,
            UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1).cgColor
        ]
        gradientLayer.locations = [0, 0.54, 1]
        gradientLayer.startPoint = CGPoint(x: 0.5, y: 0)
        gradientLayer.endPoint = CGPoint(x: 0.5, y: 1)
    }
}
