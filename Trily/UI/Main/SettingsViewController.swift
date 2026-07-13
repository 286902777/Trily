import SnapKit
import UIKit

@MainActor
final class SettingsViewController: UIViewController {
    private enum SettingItem: CaseIterable {
        case privacyPolicy
        case userAgreement
        case blacklist
        case wallet
        case editPersonalInformation

        var title: String {
            switch self {
            case .privacyPolicy:
                return "Privacy Policy"
            case .userAgreement:
                return "User Agreement"
            case .blacklist:
                return "Blacklist"
            case .wallet:
                return "Wallet"
            case .editPersonalInformation:
                return "Edit personal information"
            }
        }
    }

    private let backgroundImageView = UIImageView(image: UIImage(named: "c_bg"))
    private let backButton = UIButton(type: .system)
    private let titleLabel = UILabel()
    private lazy var collectionView = UICollectionView(frame: .zero, collectionViewLayout: makeLayout())
    private let deleteAccountButton = UIButton(type: .system)
    private let logOutButton = UIButton(type: .system)

    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
    }

    private func setupView() {
        view.backgroundColor = .black
        setupBackground()
        setupHeader()
        setupActionButtons()
        setupCollectionView()
    }

    private func setupBackground() {
        backgroundImageView.contentMode = .scaleAspectFill
        backgroundImageView.clipsToBounds = true

        view.addSubview(backgroundImageView)
        backgroundImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    private func setupHeader() {
        backButton.setImage(UIImage(systemName: "arrow.left"), for: .normal)
        backButton.tintColor = .white
        backButton.backgroundColor = UIColor.white.withAlphaComponent(0.26)
        backButton.layer.cornerRadius = 26
        backButton.layer.borderWidth = 1
        backButton.layer.borderColor = UIColor.white.withAlphaComponent(0.2).cgColor
        backButton.addTarget(self, action: #selector(handleBack), for: .touchUpInside)

        titleLabel.text = "Setting"
        titleLabel.font = .monospacedSystemFont(ofSize: 34, weight: .bold)
        titleLabel.textColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1)

        view.addSubview(backButton)
        view.addSubview(titleLabel)

        backButton.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.top.equalTo(view.safeAreaLayoutGuide).offset(27)
            make.width.height.equalTo(52)
        }

        titleLabel.snp.makeConstraints { make in
            make.leading.equalTo(backButton.snp.trailing).offset(38)
            make.centerY.equalTo(backButton)
            make.trailing.lessThanOrEqualTo(view.safeAreaLayoutGuide).offset(-20)
        }
    }

    private func setupCollectionView() {
        collectionView.backgroundColor = .clear
        collectionView.showsVerticalScrollIndicator = false
        collectionView.alwaysBounceVertical = false
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(SettingsOptionCell.self, forCellWithReuseIdentifier: SettingsOptionCell.reuseIdentifier)

        view.addSubview(collectionView)
        collectionView.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-20)
            make.top.equalTo(backButton.snp.bottom).offset(50)
            make.height.equalTo(404).priority(.high)
            make.bottom.lessThanOrEqualTo(deleteAccountButton.snp.top).offset(-32)
        }
    }

    private func setupActionButtons() {
        configureActionButton(
            deleteAccountButton,
            title: "Delete account",
            backgroundColor: UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1),
            titleColor: .black,
            borderColor: UIColor.white.withAlphaComponent(0.5)
        )
        configureActionButton(
            logOutButton,
            title: "Log out",
            backgroundColor: .black,
            titleColor: .white,
            borderColor: UIColor.white.withAlphaComponent(0.3)
        )

        deleteAccountButton.addTarget(self, action: #selector(handleDeleteAccount), for: .touchUpInside)
        logOutButton.addTarget(self, action: #selector(handleLogOut), for: .touchUpInside)

        let actionStack = UIStackView(arrangedSubviews: [deleteAccountButton, logOutButton])
        actionStack.axis = .vertical
        actionStack.alignment = .center
        actionStack.spacing = 34

        view.addSubview(actionStack)
        actionStack.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.leading.greaterThanOrEqualTo(view.safeAreaLayoutGuide).offset(48)
            make.trailing.lessThanOrEqualTo(view.safeAreaLayoutGuide).offset(-48)
            make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-44)
        }

        [deleteAccountButton, logOutButton].forEach { button in
            button.snp.makeConstraints { make in
                make.width.equalTo(288).priority(.high)
                make.width.lessThanOrEqualToSuperview()
                make.height.equalTo(62)
            }
        }
    }

    private func makeLayout() -> UICollectionViewCompositionalLayout {
        UICollectionViewCompositionalLayout { _, _ in
            let itemSize = NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1),
                heightDimension: .absolute(64)
            )
            let item = NSCollectionLayoutItem(layoutSize: itemSize)
            let group = NSCollectionLayoutGroup.vertical(layoutSize: itemSize, subitems: [item])
            let section = NSCollectionLayoutSection(group: group)
            section.interGroupSpacing = 20
            return section
        }
    }

    private func configureActionButton(
        _ button: UIButton,
        title: String,
        backgroundColor: UIColor,
        titleColor: UIColor,
        borderColor: UIColor
    ) {
        button.setTitle(title, for: .normal)
        button.setTitleColor(titleColor, for: .normal)
        button.titleLabel?.font = .monospacedSystemFont(ofSize: 24, weight: .bold)
        button.backgroundColor = backgroundColor
        button.layer.cornerRadius = 31
        button.layer.borderWidth = 1
        button.layer.borderColor = borderColor.cgColor
        button.layer.shadowColor = backgroundColor.cgColor
        button.layer.shadowOpacity = backgroundColor == .black ? 0.2 : 0.3
        button.layer.shadowOffset = CGSize(width: 0, height: 2)
        button.layer.shadowRadius = 6
    }

    @objc private func handleBack() {
        if let navigationController, navigationController.viewControllers.count > 1 {
            navigationController.popViewController(animated: true)
        } else {
            dismiss(animated: true)
        }
    }

    @objc private func handleDeleteAccount() {
        showToast(title: "Delete account", message: "Account deletion will be added later.")
    }

    @objc private func handleLogOut() {
        showToast(title: "Log out", message: "Log out will be added later.")
    }
}

extension SettingsViewController: UICollectionViewDataSource, UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        SettingItem.allCases.count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: SettingsOptionCell.reuseIdentifier,
            for: indexPath
        ) as? SettingsOptionCell else {
            return UICollectionViewCell()
        }

        cell.configure(title: SettingItem.allCases[indexPath.item].title)
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let item = SettingItem.allCases[indexPath.item]
        collectionView.deselectItem(at: indexPath, animated: true)

        switch item {
        case .wallet:
            navigationController?.pushViewController(MyDiamondsViewController(), animated: true)
        case .blacklist:
            navigationController?.pushViewController(BlacklistViewController(), animated: true)
        default:
            showToast(title: item.title, message: "\(item.title) will be added later.")
        }
    }
}

private final class SettingsOptionCell: UICollectionViewCell {
    static let reuseIdentifier = "SettingsOptionCell"

    private let titleLabel = UILabel()
    private let arrowImageView = UIImageView(image: UIImage(systemName: "arrow.right"))

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(title: String) {
        titleLabel.text = title
    }

    private func setupView() {
        contentView.backgroundColor = UIColor.white.withAlphaComponent(0.2)
        contentView.layer.cornerRadius = 32
        contentView.layer.masksToBounds = true

        titleLabel.font = .monospacedSystemFont(ofSize: 24, weight: .regular)
        titleLabel.textColor = .white
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.72

        arrowImageView.tintColor = .white
        arrowImageView.contentMode = .scaleAspectFit

        contentView.addSubview(titleLabel)
        contentView.addSubview(arrowImageView)

        titleLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(26)
            make.centerY.equalToSuperview()
            make.trailing.lessThanOrEqualTo(arrowImageView.snp.leading).offset(-16)
        }

        arrowImageView.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-24)
            make.centerY.equalToSuperview()
            make.width.equalTo(24)
            make.height.equalTo(18)
        }
    }
}
