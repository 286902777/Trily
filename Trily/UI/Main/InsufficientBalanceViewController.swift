import SnapKit
import UIKit

@MainActor
final class InsufficientBalanceViewController: UIViewController {
    var onRecharge: (() -> Void)?

    private let dimmingView = UIView()
    private let cardShadowView = UIView()
    private let cardView = UIView()
    private let glowView = UIView()
    private let titleImageView = UIImageView(image: UIImage(named: "terri"))
    private let artImageView = UIImageView(image: UIImage(named: "c_top_icon"))
    private let sparkleLeftImageView = UIImageView(image: UIImage(named: "star_icon"))
    private let sparkleRightImageView = UIImageView(image: UIImage(named: "star_icon"))
    private let noteContainerView = UIView()
    private let noteTitleLabel = UILabel()
    private let noteBodyLabel = UILabel()
    private let rechargeButton = UIButton(type: .custom)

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
        setupHeader()
        setupNote()
        setupRechargeButton()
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
        cardShadowView.backgroundColor = UIColor.white.withAlphaComponent(0.26)
        cardShadowView.layer.cornerRadius = 19
        cardShadowView.layer.shadowColor = UIColor.white.cgColor
        cardShadowView.layer.shadowOpacity = 0.16
        cardShadowView.layer.shadowOffset = .zero
        cardShadowView.layer.shadowRadius = 10

        cardView.backgroundColor = .white
        cardView.layer.cornerRadius = 16
        cardView.layer.masksToBounds = true

        glowView.backgroundColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 0.24)
        glowView.layer.cornerRadius = 76

        view.addSubview(cardShadowView)
        cardShadowView.addSubview(cardView)
        cardView.addSubview(glowView)

        cardShadowView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.equalTo(236)
            make.height.equalTo(314)
        }

        cardView.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8))
        }

        glowView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(-42)
            make.top.equalToSuperview().offset(-36)
            make.width.height.equalTo(152)
        }
    }

    private func setupHeader() {
        titleImageView.contentMode = .scaleAspectFit
        artImageView.contentMode = .scaleAspectFit
        sparkleLeftImageView.contentMode = .scaleAspectFit
        sparkleRightImageView.contentMode = .scaleAspectFit

        cardView.addSubview(titleImageView)
        cardShadowView.addSubview(artImageView)
        cardShadowView.addSubview(sparkleLeftImageView)
        cardShadowView.addSubview(sparkleRightImageView)

        titleImageView.snp.makeConstraints { make in
            make.leading.equalTo(cardView).offset(19)
            make.top.equalTo(cardView).offset(20)
            make.width.equalTo(132)
            make.height.equalTo(49)
        }

        artImageView.snp.makeConstraints { make in
            make.trailing.equalTo(cardView).offset(10)
            make.top.equalTo(cardView).offset(-30)
            make.width.equalTo(92)
            make.height.equalTo(86)
        }

        sparkleLeftImageView.snp.makeConstraints { make in
            make.leading.equalTo(cardView).offset(-23)
            make.top.equalTo(cardView).offset(48)
            make.width.height.equalTo(34)
        }

        sparkleRightImageView.snp.makeConstraints { make in
            make.trailing.equalTo(cardView).offset(20)
            make.top.equalTo(cardView).offset(114)
            make.width.height.equalTo(24)
        }
    }

    private func setupNote() {
        noteContainerView.backgroundColor = UIColor(red: 0.96, green: 0.96, blue: 0.96, alpha: 1)
        noteContainerView.layer.cornerRadius = 18
        noteContainerView.layer.masksToBounds = true

        noteTitleLabel.text = "Sorry"
        noteTitleLabel.textColor = .black
        noteTitleLabel.textAlignment = .center
        noteTitleLabel.font = .monospacedSystemFont(ofSize: 20, weight: .bold)

        noteBodyLabel.text = "your current balance is insufficient"
        noteBodyLabel.textColor = UIColor.black.withAlphaComponent(0.76)
        noteBodyLabel.textAlignment = .center
        noteBodyLabel.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        noteBodyLabel.numberOfLines = 0
        noteBodyLabel.lineBreakMode = .byWordWrapping

        cardView.addSubview(noteContainerView)
        noteContainerView.addSubview(noteTitleLabel)
        noteContainerView.addSubview(noteBodyLabel)

        noteContainerView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(18)
            make.top.equalToSuperview().offset(94)
            make.height.equalTo(118)
        }

        noteTitleLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalToSuperview().offset(22)
        }

        noteBodyLabel.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(8)
            make.top.equalTo(noteTitleLabel.snp.bottom).offset(10)
        }
    }

    private func setupRechargeButton() {
        rechargeButton.setTitle("Recharge", for: .normal)
        rechargeButton.setTitleColor(.black, for: .normal)
        rechargeButton.titleLabel?.font = .monospacedSystemFont(ofSize: 20, weight: .bold)
        rechargeButton.backgroundColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1)
        rechargeButton.layer.cornerRadius = 27
        rechargeButton.addTarget(self, action: #selector(handleRecharge), for: .touchUpInside)

        cardView.addSubview(rechargeButton)
        rechargeButton.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(36)
            make.bottom.equalToSuperview().offset(-22)
            make.height.equalTo(54)
        }
    }

    @objc private func handleRecharge() {
        if let onRecharge {
            dismiss(animated: true, completion: onRecharge)
        } else if let navigationController = presentingViewController?.navigationController {
            dismiss(animated: true) {
                navigationController.pushViewController(MyCreditsViewController(), animated: true)
            }
        } else {
            dismiss(animated: true)
        }
    }

    @objc private func dismissSelf() {
        dismiss(animated: true)
    }
}
