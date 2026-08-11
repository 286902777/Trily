import SnapKit
import UIKit

final class AppNavigationBar: UIView {
    enum Style {
        case light
        case darkTransparent
        case darkTitle
        case lightTitle
    }

    private let titleLabel = UILabel()
    private let backButton = UIButton(type: .custom)
    private var onBack: (() -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(
        title: String,
        showsBackButton: Bool = false,
        style: Style = .light,
        onBack: (() -> Void)? = nil
    ) {
        titleLabel.text = title
        backButton.isHidden = !showsBackButton
        self.onBack = onBack
        apply(style)
    }

    private func setupView() {
        titleLabel.font = .systemFont(ofSize: 18, weight: .semibold)
        titleLabel.textAlignment = .center
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.72

        backButton.setImage(backButtonImage(), for: .normal)
        backButton.isHidden = true
        backButton.adjustsImageWhenHighlighted = false
        backButton.imageView?.contentMode = .scaleAspectFit
        backButton.addTarget(self, action: #selector(handleBack), for: .touchUpInside)

        addSubview(titleLabel)
        addSubview(backButton)

        apply(.light)
    }

    private func apply(_ style: Style) {
        switch style {
        case .light:
            updateLayout(buttonSize: 40, height: 44, titleLeading: nil, backLeading: 20)
            backgroundColor = .systemBackground
            titleLabel.font = .systemFont(ofSize: 18, weight: .semibold)
            titleLabel.textColor = .label
            titleLabel.textAlignment = .center
            backButton.setImage(backButtonImage(), for: .normal)
            backButton.tintColor = nil
            backButton.backgroundColor = .clear
            backButton.layer.cornerRadius = 0
            backButton.layer.borderWidth = 0
            backButton.layer.borderColor = UIColor.clear.cgColor

        case .darkTransparent:
            updateLayout(buttonSize: 40, height: 44, titleLeading: nil, backLeading: 20)
            backgroundColor = .clear
            titleLabel.font = .systemFont(ofSize: 18, weight: .semibold)
            titleLabel.textColor = .white
            titleLabel.textAlignment = .center
            backButton.setImage(backButtonImage(), for: .normal)
            backButton.tintColor = nil
            backButton.backgroundColor = .clear
            backButton.layer.cornerRadius = 0
            backButton.layer.borderWidth = 0
            backButton.layer.borderColor = UIColor.clear.cgColor

        case .darkTitle:
            updateLayout(buttonSize: 40, height: 44, titleLeading: 12, backLeading: 0)
            backgroundColor = .clear
            titleLabel.font = .monospacedSystemFont(ofSize: 20, weight: .bold)
            titleLabel.textColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1)
            titleLabel.textAlignment = .left
            backButton.setImage(backButtonImage(), for: .normal)
            backButton.tintColor = nil
            backButton.backgroundColor = .clear
            backButton.layer.cornerRadius = 0
            backButton.layer.borderWidth = 0
            backButton.layer.borderColor = UIColor.clear.cgColor
            backButton.layer.shadowOpacity = 0

        case .lightTitle:
            updateLayout(buttonSize: 40, height: 44, titleLeading: 12, backLeading: 0)
            backgroundColor = .clear
            titleLabel.font = .monospacedSystemFont(ofSize: 20, weight: .bold)
            titleLabel.textColor = .black
            titleLabel.textAlignment = .left
            backButton.setImage(backButtonImage(), for: .normal)
            backButton.tintColor = nil
            backButton.backgroundColor = .clear
            backButton.layer.cornerRadius = 0
            backButton.layer.borderWidth = 0
            backButton.layer.borderColor = UIColor.clear.cgColor
            backButton.layer.shadowOpacity = 0
        }
    }

    private func updateLayout(buttonSize: CGFloat, height: CGFloat, titleLeading: CGFloat?, backLeading: CGFloat) {
        snp.remakeConstraints { make in
            make.height.equalTo(height)
        }

        backButton.snp.remakeConstraints { make in
            make.leading.equalToSuperview().offset(backLeading)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(buttonSize)
        }

        titleLabel.snp.remakeConstraints { make in
            make.centerY.equalToSuperview()
            make.trailing.lessThanOrEqualToSuperview()
            if let titleLeading {
                make.leading.equalTo(backButton.snp.trailing).offset(titleLeading)
            } else {
                make.leading.greaterThanOrEqualTo(backButton.snp.trailing).offset(12)
                make.centerX.equalToSuperview()
            }
        }
    }

    private func backButtonImage() -> UIImage? {
        UIImage(named: "trily_back_button")?.withRenderingMode(.alwaysOriginal)
    }

    @objc private func handleBack() {
        onBack?()
    }
}
