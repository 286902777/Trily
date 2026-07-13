import SnapKit
import UIKit

final class AppNavigationBar: UIView {
    enum Style {
        case light
        case darkTransparent
    }

    private let titleLabel = UILabel()
    private let backButton = UIButton(type: .system)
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

        backButton.setImage(UIImage(systemName: "chevron.left"), for: .normal)
        backButton.isHidden = true
        backButton.addTarget(self, action: #selector(handleBack), for: .touchUpInside)

        addSubview(titleLabel)
        addSubview(backButton)

        snp.makeConstraints { make in
            make.height.equalTo(52)
        }

        backButton.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(16)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(36)
        }

        titleLabel.snp.makeConstraints { make in
            make.leading.greaterThanOrEqualTo(backButton.snp.trailing).offset(12)
            make.centerX.equalToSuperview()
            make.centerY.equalToSuperview()
        }

        apply(.light)
    }

    private func apply(_ style: Style) {
        switch style {
        case .light:
            backgroundColor = .systemBackground
            titleLabel.textColor = .label
            backButton.setImage(UIImage(systemName: "chevron.left"), for: .normal)
            backButton.tintColor = .label
            backButton.backgroundColor = .clear
            backButton.layer.cornerRadius = 0
            backButton.layer.borderWidth = 0
            backButton.layer.borderColor = UIColor.clear.cgColor

        case .darkTransparent:
            backgroundColor = .clear
            titleLabel.textColor = .white
            backButton.setImage(UIImage(systemName: "arrow.left"), for: .normal)
            backButton.tintColor = .white
            backButton.backgroundColor = UIColor.white.withAlphaComponent(0.26)
            backButton.layer.cornerRadius = 18
            backButton.layer.borderWidth = 1
            backButton.layer.borderColor = UIColor.white.withAlphaComponent(0.22).cgColor
        }
    }

    @objc private func handleBack() {
        onBack?()
    }
}
