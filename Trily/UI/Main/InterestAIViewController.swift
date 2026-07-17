import SnapKit
import UIKit

@MainActor
final class InterestAIViewController: UIViewController {
    private let navigationBar = AppNavigationBar()
    private let cardView = UIView()
    private let cardBackgroundImageView = UIImageView(image: UIImage(named: "chat_bg"))
    private let personImageView = UIImageView(image: UIImage(named: "pople_bg"))
    private let bubbleView = UIView()
    private let bubbleLabel = UILabel()
    private let titleLabel = UILabel()
    private let bodyLabel = UILabel()
    private let actionBarView = UIView()
    private let starImageView = UIImageView(image: UIImage(named: "image"))
    private let pointsLabel = UILabel()
    private let chatButton = UIButton(type: .custom)

    override var preferredStatusBarStyle: UIStatusBarStyle {
        .lightContent
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
    }

    private func setupView() {
        view.backgroundColor = .black
        setupNavigation()
        setupCard()
        setupActionBar()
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

        bubbleLabel.text = "Hello! I will be here to assist you in solving any problems and ensure you have a perfect journey."
        bubbleLabel.font = .monospacedSystemFont(ofSize: 10, weight: .regular)
        bubbleLabel.textColor = UIColor(red: 0.19, green: 0.15, blue: 0.17, alpha: 1)
        bubbleLabel.numberOfLines = 3

        titleLabel.text = "Trily AI"
        titleLabel.font = .monospacedSystemFont(ofSize: 24, weight: .bold)
        titleLabel.textColor = UIColor(red: 0.31, green: 0.10, blue: 0.13, alpha: 1)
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
        paragraphStyle.lineSpacing = 6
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
            make.top.equalTo(navigationBar.snp.bottom).offset(22)
            make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-130)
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
            make.leading.equalToSuperview().offset(32)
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
        actionBarView.backgroundColor = UIColor(red: 0.69, green: 0.55, blue: 0.98, alpha: 1)
        actionBarView.layer.cornerRadius = 31
        actionBarView.layer.borderWidth = 2
        actionBarView.layer.borderColor = UIColor.white.withAlphaComponent(0.35).cgColor
        actionBarView.layer.shadowColor = UIColor(red: 0.84, green: 0.70, blue: 1.0, alpha: 1).cgColor
        actionBarView.layer.shadowOpacity = 0.45
        actionBarView.layer.shadowOffset = .zero
        actionBarView.layer.shadowRadius = 8

        starImageView.contentMode = .scaleAspectFit

        pointsLabel.text = "100"
        pointsLabel.font = .monospacedSystemFont(ofSize: 18, weight: .regular)
        pointsLabel.textColor = .white

        chatButton.setTitle("Chat", for: .normal)
        chatButton.setTitleColor(.white, for: .normal)
        chatButton.titleLabel?.font = .monospacedSystemFont(ofSize: 16, weight: .regular)
        chatButton.backgroundColor = .black
        chatButton.layer.cornerRadius = 22
        chatButton.addTarget(self, action: #selector(openChat), for: .touchUpInside)

        view.addSubview(actionBarView)
        actionBarView.addSubview(starImageView)
        actionBarView.addSubview(pointsLabel)
        actionBarView.addSubview(chatButton)

        actionBarView.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(48)
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-48)
            make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-40)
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

        chatButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-10)
            make.centerY.equalToSuperview()
            make.width.equalTo(74)
            make.height.equalTo(44)
        }
    }

    @objc private func openChat() {
        let controller = InterestAIChatViewController()
        controller.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(controller, animated: true)
    }
}
