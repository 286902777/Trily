import SnapKit
import UIKit

@MainActor
final class TrilyAIAssistantViewController: UIViewController {
    private let session: AppSession
    private let balanceStore: CreditBalanceStore
    private let onLogOut: () -> Void
    private let backgroundImageView = UIImageView(image: UIImage(named: "trily_page_background"))
    private let navigationBar = AppNavigationBar()
    private let cardView = UIView()
    private let cardBackgroundImageView = UIImageView(image: UIImage(named: "interest_ai_card_bg"))
    private let personImageView = UIImageView(image: UIImage(named: "pople_bg"))
    private let bubbleView = UIView()
    private let bubbleLabel = UILabel()
    private let titleLabel = UILabel()
    private let bodyLabel = UILabel()
    private let actionBarView = UIView()
    private let starImageView = UIImageView(image: UIImage(named: "image"))
    private let pointsLabel = UILabel()
    private let conversationButton = UIButton(type: .custom)

    init(
        session: AppSession,
        balanceStore: CreditBalanceStore = CreditBalanceStore(),
        onLogOut: @escaping () -> Void
    ) {
        self.session = session
        self.balanceStore = balanceStore
        self.onLogOut = onLogOut
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override var preferredStatusBarStyle: UIStatusBarStyle {
        .darkContent
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        conversationButton.isEnabled = true
    }

    private func setupView() {
        view.backgroundColor = .white
        setupBackground()
        setupNavigation()
        setupCard()
        setupActionBar()
    }

    private func setupBackground() {
        backgroundImageView.contentMode = .scaleAspectFill
        backgroundImageView.clipsToBounds = true

        view.addSubview(backgroundImageView)
        backgroundImageView.snp.makeConstraints { make in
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

        view.addSubview(navigationBar)
        navigationBar.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.top.equalTo(view.safeAreaLayoutGuide).offset(12)
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-20)
        }
    }

    private func setupCard() {
        cardView.clipsToBounds = false
        cardView.layer.cornerRadius = 18

        cardBackgroundImageView.contentMode = .scaleAspectFill
        cardBackgroundImageView.clipsToBounds = true
        cardBackgroundImageView.layer.cornerRadius = 18
        cardBackgroundImageView.layer.masksToBounds = true

        personImageView.contentMode = .scaleAspectFit
        personImageView.clipsToBounds = false

        bubbleView.backgroundColor = .white
        bubbleView.layer.cornerRadius = 16
        bubbleView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMinXMaxYCorner, .layerMaxXMaxYCorner]
        bubbleView.layer.masksToBounds = true

        bubbleLabel.text = "Hello! I'm here to assist with your travel plans and make your journey perfect."
        bubbleLabel.font = .monospacedSystemFont(ofSize: 10, weight: .regular)
        bubbleLabel.textColor = UIColor(red: 0.19, green: 0.15, blue: 0.17, alpha: 1)
        bubbleLabel.numberOfLines = 3

        titleLabel.text = "Trily AI"
        titleLabel.font = .monospacedSystemFont(ofSize: 24, weight: .bold)
        titleLabel.textColor = UIColor(
            red: 74.0 / 255.0,
            green: 32.0 / 255.0,
            blue: 25.0 / 255.0,
            alpha: 1
        )
        titleLabel.textAlignment = .center

        let bodyText = """
        Hi! I'm Trily AI, your go-to
        travel buddy. Whether you're
        chasing mountain views, hunting
        for hidden food spots, or
        planning your next adventure,
        I'm here to share tips, spark
        ideas, and make every trip
        planning chat fun and exciting.
        Ready to wander the world and
        craft your perfect journey?
        Let's go explore something
        amazing today!
        """
        let bodyFont = UIFont.monospacedSystemFont(ofSize: 16, weight: .regular)
        let bodyColor = UIColor(red: 0.22, green: 0.14, blue: 0.17, alpha: 1)
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.alignment = .center
        paragraphStyle.lineSpacing = 10
        bodyLabel.attributedText = NSAttributedString(
            string: bodyText,
            attributes: [
                .font: bodyFont,
                .foregroundColor: bodyColor,
                .paragraphStyle: paragraphStyle
            ]
        )
        bodyLabel.font = bodyFont
        bodyLabel.textColor = bodyColor
        bodyLabel.textAlignment = .center
        bodyLabel.numberOfLines = 0
        bodyLabel.lineBreakMode = .byWordWrapping

        view.addSubview(cardView)
        cardView.addSubview(cardBackgroundImageView)
        cardView.addSubview(personImageView)
        cardView.addSubview(bubbleView)
        bubbleView.addSubview(bubbleLabel)
        cardView.addSubview(titleLabel)
        cardView.addSubview(bodyLabel)

        cardView.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-20)
            make.top.equalTo(navigationBar.snp.bottom).offset(13)
            make.height.equalTo(557)
        }

        cardBackgroundImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        personImageView.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(6)
            make.top.equalToSuperview().offset(-64)
            make.width.equalTo(132)
            make.height.equalTo(202)
        }

        bubbleView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(25)
            make.top.equalToSuperview().offset(28)
            make.trailing.equalToSuperview().offset(-102)
            make.height.equalTo(76)
        }

        bubbleLabel.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(12)
            make.centerY.equalToSuperview()
        }

        titleLabel.snp.makeConstraints { make in
            make.top.equalTo(bubbleView.snp.bottom).offset(18)
            make.centerX.equalToSuperview()
            make.leading.greaterThanOrEqualToSuperview().offset(24)
            make.trailing.lessThanOrEqualToSuperview().offset(-24)
        }

        bodyLabel.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(28)
            make.top.equalTo(titleLabel.snp.bottom).offset(22)
            make.bottom.lessThanOrEqualToSuperview().offset(-28)
        }
    }

    private func setupActionBar() {
        actionBarView.backgroundColor = UIColor(
            red: 182.0 / 255.0,
            green: 160.0 / 255.0,
            blue: 1,
            alpha: 1
        )
        actionBarView.layer.cornerRadius = 31
        actionBarView.layer.borderWidth = 2
        actionBarView.layer.borderColor = UIColor.white.withAlphaComponent(0.35).cgColor
        actionBarView.layer.shadowColor = UIColor(red: 0.84, green: 0.70, blue: 1.0, alpha: 1).cgColor
        actionBarView.layer.shadowOpacity = 0.45
        actionBarView.layer.shadowOffset = .zero
        actionBarView.layer.shadowRadius = 8

        starImageView.contentMode = .scaleAspectFit

        pointsLabel.text = "\(TrilyCreditCost.standard)"
        pointsLabel.font = .monospacedSystemFont(ofSize: 18, weight: .regular)
        pointsLabel.textColor = .white

        conversationButton.setTitle("Chat", for: .normal)
        conversationButton.setTitleColor(.white, for: .normal)
        conversationButton.titleLabel?.font = .monospacedSystemFont(ofSize: 16, weight: .regular)
        conversationButton.backgroundColor = .black
        conversationButton.layer.cornerRadius = 22
        conversationButton.addTarget(self, action: #selector(openConversation), for: .touchUpInside)

        view.addSubview(actionBarView)
        actionBarView.addSubview(starImageView)
        actionBarView.addSubview(pointsLabel)
        actionBarView.addSubview(conversationButton)

        actionBarView.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(48)
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-48)
            make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-15)
            make.height.equalTo(62)
        }

        starImageView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(70)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(31)
        }

        pointsLabel.snp.makeConstraints { make in
            make.leading.equalTo(starImageView.snp.trailing).offset(18)
            make.centerY.equalToSuperview()
        }

        conversationButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-10)
            make.centerY.equalToSuperview()
            make.width.equalTo(74)
            make.height.equalTo(44)
        }
    }

    @objc private func openConversation() {
        guard conversationButton.isEnabled else { return }

        if session.currentMember?.isGuest == true {
            presentLogInPrompt()
            return
        }

        conversationButton.isEnabled = false

        guard let memberID = session.currentMember?.id else {
            conversationButton.isEnabled = true
            ToastManager.shared.show(note: "Please log in first.", in: self.view)
            return
        }

        do {
            guard try balanceStore.balance(for: memberID) >= TrilyCreditCost.standard else {
                conversationButton.isEnabled = true
                presentInsufficientBalance()
                return
            }
        } catch {
            conversationButton.isEnabled = true
            ToastManager.shared.show(note: "Unable to check your balance right now.", in: self.view)
            return
        }

        presentSpendConfirmation(memberID: memberID)
    }

    private func presentSpendConfirmation(memberID: UUID) {
        let controller = TrilySpendConfirmationViewController()
        controller.onCancel = { [weak self] in
            self?.conversationButton.isEnabled = true
        }
        controller.onConfirm = { [weak self] in
            self?.completeConversationPurchase(memberID: memberID)
        }
        controller.modalPresentationStyle = .overFullScreen
        controller.modalTransitionStyle = .crossDissolve
        present(controller, animated: true)
    }

    private func completeConversationPurchase(memberID: UUID) {
        showLoading(note: "Processing...")
        do {
            guard try balanceStore.spend(TrilyCreditCost.standard, for: memberID) else {
                hideLoading()
                conversationButton.isEnabled = true
                presentInsufficientBalance()
                return
            }
        } catch {
            hideLoading()
            conversationButton.isEnabled = true
            ToastManager.shared.show(note: "Unable to update your balance right now.", in: self.view)
            return
        }

        hideLoading()
        let controller = TrilyAIChatViewController()
        controller.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(controller, animated: true)
    }

    private func presentLogInPrompt() {
        guard presentedViewController == nil else { return }
        let controller = TrilyAuthenticationPromptViewController()
        controller.onLogIn = { [weak self] in
            self?.onLogOut()
        }
        controller.modalPresentationStyle = .overFullScreen
        controller.modalTransitionStyle = .crossDissolve
        present(controller, animated: true)
    }

    private func presentInsufficientBalance() {
        let controller = TrilyLowBalanceViewController()
        controller.onRecharge = { [weak self] in
            guard let self else { return }
            guard session.currentMember?.isGuest != true else {
                presentLogInPrompt()
                return
            }
            let creditsController = TrilyWalletViewController(session: session)
            creditsController.hidesBottomBarWhenPushed = true
            navigationController?.pushViewController(creditsController, animated: true)
        }
        controller.modalPresentationStyle = .overFullScreen
        controller.modalTransitionStyle = .crossDissolve
        present(controller, animated: true)
    }
}
