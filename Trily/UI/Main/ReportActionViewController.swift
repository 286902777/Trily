import SnapKit
import UIKit

@MainActor
final class ReportActionViewController: UIViewController {
    private let currentMemberID: UUID?
    private let targetMemberID: UUID?
    private let memberRepository: MemberRepository?
    private let onShielded: () -> Void
    private let dimmingView = UIView()
    private let backgroundImageView = UIImageView(image: UIImage(named: "re_bg"))
    private let cardShadowView = UIView()
    private let cardView = UIView()
    private let logoContainerView = UIImageView(image: UIImage(named: "delete_icon"))
    private let starImageView = UIImageView(image: UIImage(named: "re_icon"))
    private let reportButton = UIButton(type: .custom)
    private let shieldButton = UIButton(type: .custom)
    private let cancelButton = UIButton(type: .custom)
    private var isShielding = false

    init(
        currentMemberID: UUID? = nil,
        targetMemberID: UUID? = nil,
        memberRepository: MemberRepository? = nil,
        onShielded: @escaping () -> Void = {}
    ) {
        self.currentMemberID = currentMemberID
        self.targetMemberID = targetMemberID
        self.memberRepository = memberRepository
        self.onShielded = onShielded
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
        view.backgroundColor = .clear
        setupDimmingView()
        setupCard()
        setupLogo()
        setupButtons()
    }

    private func setupDimmingView() {
        dimmingView.backgroundColor = UIColor(red: 0.05, green: 0.02, blue: 0.06, alpha: 0.78)
        view.addSubview(dimmingView)
        dimmingView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    private func setupCard() {
        cardShadowView.backgroundColor = UIColor.white.withAlphaComponent(0.28)
        cardShadowView.layer.cornerRadius = 18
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
        cardShadowView.addSubview(starImageView)

        cardShadowView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.equalTo(234)
            make.height.equalTo(314)
        }

        cardView.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8))
        }

        backgroundImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }


        starImageView.contentMode = .scaleAspectFit
        starImageView.snp.makeConstraints { make in
            make.trailing.equalTo(cardView).offset(8)
            make.top.equalTo(cardView).offset(-44)
            make.width.height.equalTo(118)
        }
    }

    private func setupLogo() {
        logoContainerView.contentMode = .scaleAspectFit
        logoContainerView.clipsToBounds = false

        cardView.addSubview(logoContainerView)

        logoContainerView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(18)
            make.top.equalToSuperview().offset(24)
            make.width.equalTo(78)
            make.height.equalTo(28)
        }
    }

    private func setupButtons() {
        configureActionButton(reportButton, title: "Report", isPrimary: false)
        configureActionButton(shieldButton, title: "Shield", isPrimary: false)
        configureActionButton(cancelButton, title: "Cancel", isPrimary: true)

        reportButton.addTarget(self, action: #selector(reportMember), for: .touchUpInside)
        shieldButton.addTarget(self, action: #selector(shieldMember), for: .touchUpInside)
        cancelButton.addTarget(self, action: #selector(dismissSelf), for: .touchUpInside)

        let stackView = UIStackView(arrangedSubviews: [reportButton, shieldButton, cancelButton])
        stackView.axis = .vertical
        stackView.alignment = .fill
        stackView.spacing = 16

        cardView.addSubview(stackView)
        stackView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(36)
            make.bottom.equalToSuperview().offset(-28)
        }

        [reportButton, shieldButton, cancelButton].forEach { button in
            button.snp.makeConstraints { make in
                make.height.equalTo(48)
            }
        }
    }

    private func configureActionButton(_ button: UIButton, title: String, isPrimary: Bool) {
        button.setTitle(title, for: .normal)
        button.setTitleColor(.black, for: .normal)
        button.titleLabel?.font = .monospacedSystemFont(ofSize: isPrimary ? 20 : 16, weight: isPrimary ? .bold : .regular)
        button.backgroundColor = isPrimary ? UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1) : .white
        button.layer.cornerRadius = 24
        button.layer.borderWidth = isPrimary ? 0 : 1
        button.layer.borderColor = UIColor.black.withAlphaComponent(0.05).cgColor
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowOpacity = isPrimary ? 0.08 : 0.07
        button.layer.shadowOffset = CGSize(width: 0, height: 3)
        button.layer.shadowRadius = 7
    }

    @objc private func reportMember() {
        guard let presentingViewController else { return }

        dismiss(animated: true) {
            let controller = ReportDetailViewController()
            controller.hidesBottomBarWhenPushed = true

            if let navigationController = presentingViewController.navigationController {
                navigationController.pushViewController(controller, animated: true)
            } else {
                let navigationController = SwipeBackNavigationController(rootViewController: controller)
                navigationController.setNavigationBarHidden(true, animated: false)
                navigationController.modalPresentationStyle = .fullScreen
                presentingViewController.present(navigationController, animated: true)
            }
        }
    }

    @objc private func shieldMember() {
        guard !isShielding else { return }
        guard let currentMemberID, let targetMemberID, let memberRepository,
              currentMemberID != targetMemberID else {
            showToast(title: "Shield", note: "Unable to add this member to the blacklist.")
            return
        }

        isShielding = true
        showLoading(note: "Adding to blacklist...")

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            guard let self else { return }
            do {
                try memberRepository.blockMember(currentMemberID: currentMemberID, targetMemberID: targetMemberID)
                NotificationCenter.default.post(
                    name: .trilyRestrictionListChanged,
                    object: targetMemberID,
                    userInfo: ["currentMemberID": currentMemberID]
                )
                hideLoading(animated: false)
                let toastHostView = view.window
                dismiss(animated: true) { [onShielded] in
                    onShielded()
                    guard let toastHostView else { return }
                    ToastManager.shared.show(
                        title: "Shield",
                        note: "Added to blacklist.",
                        in: toastHostView
                    )
                }
            } catch {
                isShielding = false
                hideLoading(animated: false)
                showToast(title: "Shield", note: "Unable to update the blacklist right now.")
            }
        }
    }

    @objc private func dismissSelf() {
        dismiss(animated: true)
    }
}
