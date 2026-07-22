import SnapKit
import UIKit

@MainActor
final class SettingsViewController: UIViewController {
    private enum SettingItem: CaseIterable {
        case privacyPolicy
        case memberAgreement
        case blacklist
        case wallet
        case editPersonalInformation

        var title: String {
            switch self {
            case .privacyPolicy:
                return "Privacy Policy"
            case .memberAgreement:
                return "Member Agreement"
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
    private let session: AppSession
    private let memberRepository: MemberRepository
    private let onLogOut: () -> Void
    private let navigationBar = AppNavigationBar()
    private lazy var collectionView = UICollectionView(frame: .zero, collectionViewLayout: makeLayout())
    private let emptyView = TEmptyView()
    private let deleteAccountButton = UIButton(type: .custom)
    private let logOutButton = UIButton(type: .custom)

    init(session: AppSession, memberRepository: MemberRepository, onLogOut: @escaping () -> Void) {
        self.session = session
        self.memberRepository = memberRepository
        self.onLogOut = onLogOut
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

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
        setupEmptyView()
        updateEmptyState()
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
        navigationBar.configure(
            title: "Setting",
            showsBackButton: true,
            style: .darkTitle,
            onBack: { [weak self] in
                self?.handleBack()
            }
        )

        view.addSubview(navigationBar)
        navigationBar.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.top.equalTo(view.safeAreaLayoutGuide).offset(12)
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-20)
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
            make.top.equalTo(navigationBar.snp.bottom).offset(32)
            make.bottom.equalTo(deleteAccountButton.snp.top).offset(-32)
        }
    }

    private func setupEmptyView() {
        view.addSubview(emptyView)
        emptyView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.top.bottom.equalTo(collectionView)
        }
    }

    private func updateEmptyState() {
        let isEmpty = SettingItem.allCases.isEmpty
        emptyView.isHidden = !isEmpty
        collectionView.isHidden = isEmpty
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
                heightDimension: .absolute(52)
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
        button.titleLabel?.font = .monospacedSystemFont(ofSize: 20, weight: .bold)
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
        let controller = DeleteAccountConfirmViewController()
        controller.modalPresentationStyle = .overFullScreen
        controller.modalTransitionStyle = .crossDissolve
        controller.onSure = { [weak self] in
            self?.deleteAccount()
        }
        present(controller, animated: true)
    }

    @objc private func handleLogOut() {
        guard logOutButton.isEnabled else { return }
        logOutButton.isEnabled = false
        showLoading(note: "Logging out...")

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { [weak self] in
            guard let self else { return }
            self.hideLoading(animated: false)
            self.onLogOut()
        }
    }

    private func showLoginPrompt() {
        let controller = LogInPromptViewController()
        controller.modalPresentationStyle = .overFullScreen
        controller.modalTransitionStyle = .crossDissolve
        controller.onLogIn = { [weak self] in
            self?.onLogOut()
        }
        present(controller, animated: true)
    }

    private func deleteAccount() {
        guard let memberID = session.currentMember?.id else {
            showToast(title: "Delete account", note: "Member information is unavailable.")
            return
        }

        performLoadingOperation(note: "Deleting account...") { [weak self] in
            guard let self else { return }
            do {
                try memberRepository.deleteMember(id: memberID)
                onLogOut()
            } catch {
                showToast(title: "Delete account", note: "Failed to delete the account. Please try again later.")
            }
        }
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
        case .privacyPolicy:
            openWebPage(
                title: item.title,
                urlString: "https://sites.google.com/view/trily/private"
            )
        case .memberAgreement:
            openWebPage(
                title: item.title,
                urlString: "https://sites.google.com/view/trily/members"
            )
        case .wallet:
            guard session.currentMember?.isGuest != true else {
                showLoginPrompt()
                return
            }
            navigationController?.pushViewController(MyCreditsViewController(session: session), animated: true)
        case .blacklist:
            guard let currentMemberID = session.currentMember?.id else { return }
            navigationController?.pushViewController(
                BlacklistViewController(currentMemberID: currentMemberID, memberRepository: memberRepository),
                animated: true
            )
        case .editPersonalInformation:
            openEditProfile()
        }
    }

    private func openWebPage(title: String, urlString: String) {
        guard let url = URL(string: urlString) else {
            showToast(title: title, note: "Page address is unavailable.")
            return
        }

        let controller = WebViewController(title: title, url: url)
        controller.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(controller, animated: true)
    }

    private func openEditProfile() {
        guard let member = session.currentMember else {
            showToast(title: "Edit personal information", note: "Member information is unavailable.")
            return
        }

        let controller = EditProfileViewController(
            member: member,
            memberRepository: memberRepository,
            onSaved: { [weak self] updatedMember in
                self?.session.currentMember = updatedMember
                NotificationCenter.default.post(
                    name: .trilyCurrentMemberProfileChanged,
                    object: updatedMember
                )
                self?.navigationController?.popViewController(animated: true)
            }
        )
        controller.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(controller, animated: true)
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
        contentView.layer.cornerRadius = 26
        contentView.layer.masksToBounds = true

        titleLabel.font = .monospacedSystemFont(ofSize: 16, weight: .regular)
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
