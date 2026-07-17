import SnapKit
import UIKit

nonisolated private struct DiamondPackage: Hashable, Sendable {
    let amount: Int
    let price: String
    let productID: String
}

@MainActor
final class MyDiamondsViewController: UIViewController {
    private let session: AppSession
    private let balanceStore = DiamondBalanceStore()
    private let backgroundImageView = UIImageView(image: UIImage(named: "c_bg"))
    private let navigationBar = AppNavigationBar()
    private let balanceShadowView = UIView()
    private let balanceCardView = GradientView()
    private let balanceTitleLabel = UILabel()
    private let balanceIconView = UIImageView(image: UIImage(named: "image"))
    private let balanceValueLabel = UILabel()
    private let balanceArtImageView = UIImageView(image: UIImage(named: "image_01"))
    private lazy var collectionView = UICollectionView(frame: .zero, collectionViewLayout: makeLayout())
    private let emptyView = TEmptyView()
    private let rechargeButton = UIButton(type: .custom)

    private let packages: [DiamondPackage] = [
        DiamondPackage(amount: 400, price: "$0.99", productID: "mjeuwwzfvtlxxhyx"),
        DiamondPackage(amount: 800, price: "$1.99", productID: "atrstguztmdvmgif"),
        DiamondPackage(amount: 2450, price: "$4.99", productID: "tjfffowogdturgaw"),
        DiamondPackage(amount: 5150, price: "$9.99", productID: "cfhmabdnutsuvnks"),
        DiamondPackage(amount: 10800, price: "$19.99", productID: "zelzabkpgkmwlprl"),
        DiamondPackage(amount: 29400, price: "$49.99", productID: "rfdqdszuycclkgre"),
        DiamondPackage(amount: 63700, price: "$99.99", productID: "junafdwpeyzvanfx")
    ]

    private var selectedPackage: DiamondPackage?
    private var dataSource: UICollectionViewDiffableDataSource<Int, DiamondPackage>?

    init(session: AppSession = AppSession()) {
        self.session = session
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
        selectedPackage = packages.first
        setupView()
        applySnapshot()
        refreshBalance()
    }

    private func setupView() {
        view.backgroundColor = .black
        setupBackground()
        setupHeader()
        setupBalanceCard()
        setupCollectionView()
        setupEmptyView()
        setupRechargeButton()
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
            title: "My diamonds",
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

    private func setupBalanceCard() {
        balanceShadowView.backgroundColor = UIColor.white.withAlphaComponent(0.18)
        balanceShadowView.clipsToBounds = false
        balanceShadowView.layer.cornerRadius = 24
        balanceShadowView.layer.shadowColor = UIColor.white.cgColor
        balanceShadowView.layer.shadowOpacity = 0.20
        balanceShadowView.layer.shadowOffset = CGSize(width: 0, height: 0)
        balanceShadowView.layer.shadowRadius = 10

        balanceCardView.layer.cornerRadius = 22
        balanceCardView.layer.masksToBounds = true
        balanceCardView.startColor = UIColor(red: 0.94, green: 1.0, blue: 0.58, alpha: 1)
        balanceCardView.endColor = UIColor(red: 1.0, green: 0.90, blue: 1.0, alpha: 1)

        balanceTitleLabel.text = "My diamonds"
        balanceTitleLabel.font = .monospacedSystemFont(ofSize: 20, weight: .bold)
        balanceTitleLabel.textColor = .black
        balanceTitleLabel.adjustsFontSizeToFitWidth = true
        balanceTitleLabel.minimumScaleFactor = 0.72

        balanceIconView.contentMode = .scaleAspectFit
        balanceValueLabel.text = nil
        balanceValueLabel.font = .monospacedSystemFont(ofSize: 20, weight: .regular)
        balanceValueLabel.textColor = .black

        balanceArtImageView.contentMode = .scaleAspectFit

        view.addSubview(balanceShadowView)
        balanceShadowView.addSubview(balanceCardView)
        balanceCardView.addSubview(balanceTitleLabel)
        balanceCardView.addSubview(balanceIconView)
        balanceCardView.addSubview(balanceValueLabel)
        balanceShadowView.addSubview(balanceArtImageView)

        balanceShadowView.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-20)
            make.top.equalTo(navigationBar.snp.bottom).offset(16)
            make.height.equalTo(98)
        }

        balanceCardView.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(8)
        }

        balanceTitleLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(17)
            make.top.equalToSuperview().offset(13)
            make.trailing.lessThanOrEqualTo(balanceArtImageView.snp.leading).offset(-8)
        }

        balanceIconView.snp.makeConstraints { make in
            make.leading.equalTo(balanceTitleLabel).offset(8)
            make.top.equalTo(balanceTitleLabel.snp.bottom).offset(4)
            make.width.height.equalTo(40)
        }

        balanceValueLabel.snp.makeConstraints { make in
            make.leading.equalTo(balanceIconView.snp.trailing).offset(8)
            make.centerY.equalTo(balanceIconView)
        }

        balanceArtImageView.snp.makeConstraints { make in
            make.trailing.bottom.equalToSuperview()
            make.width.height.equalTo(128)
        }
    }

    private func setupCollectionView() {
        collectionView.backgroundColor = .clear
        collectionView.showsVerticalScrollIndicator = false
        collectionView.alwaysBounceVertical = true
        collectionView.delegate = self
        collectionView.register(DiamondPackageCell.self, forCellWithReuseIdentifier: DiamondPackageCell.reuseIdentifier)

        dataSource = UICollectionViewDiffableDataSource<Int, DiamondPackage>(
            collectionView: collectionView
        ) { [weak self] collectionView, indexPath, package in
            guard let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: DiamondPackageCell.reuseIdentifier,
                for: indexPath
            ) as? DiamondPackageCell else {
                return UICollectionViewCell()
            }
            cell.configure(with: package, isSelected: self?.selectedPackage == package)
            return cell
        }

        view.addSubview(collectionView)
        collectionView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.top.equalTo(balanceShadowView.snp.bottom).offset(21)
            make.bottom.equalToSuperview()
        }
    }

    private func setupEmptyView() {
        view.addSubview(emptyView)
        emptyView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.top.bottom.equalTo(collectionView)
        }
    }

    private func setupRechargeButton() {
        rechargeButton.setTitle("Recharge", for: .normal)
        rechargeButton.setTitleColor(.black, for: .normal)
        rechargeButton.titleLabel?.font = .monospacedSystemFont(ofSize: 20, weight: .bold)
        rechargeButton.backgroundColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1)
        rechargeButton.layer.cornerRadius = 31
        rechargeButton.layer.borderWidth = 1
        rechargeButton.layer.borderColor = UIColor.white.withAlphaComponent(0.65).cgColor
        rechargeButton.layer.shadowColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1).cgColor
        rechargeButton.layer.shadowOpacity = 0.34
        rechargeButton.layer.shadowOffset = CGSize(width: 0, height: 0)
        rechargeButton.layer.shadowRadius = 10
        rechargeButton.addTarget(self, action: #selector(handleRecharge), for: .touchUpInside)

        view.addSubview(rechargeButton)
        rechargeButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.width.equalTo(230)
            make.height.equalTo(62)
            make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-18)
        }
    }

    private func makeLayout() -> UICollectionViewLayout {
        let itemSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1),
            heightDimension: .absolute(65)
        )
        let item = NSCollectionLayoutItem(layoutSize: itemSize)
        let group = NSCollectionLayoutGroup.vertical(layoutSize: itemSize, subitems: [item])
        let section = NSCollectionLayoutSection(group: group)
        section.interGroupSpacing = 12
        section.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 20, bottom: 104, trailing: 20)
        return UICollectionViewCompositionalLayout(section: section)
    }

    private func applySnapshot() {
        var snapshot = NSDiffableDataSourceSnapshot<Int, DiamondPackage>()
        snapshot.appendSections([0])
        snapshot.appendItems(packages)
        dataSource?.apply(snapshot, animatingDifferences: false)
        updateEmptyState()
    }

    private func updateEmptyState() {
        let isEmpty = packages.isEmpty
        emptyView.isHidden = !isEmpty
        collectionView.isHidden = isEmpty
    }

    @objc private func handleBack() {
        if let navigationController, navigationController.viewControllers.count > 1 {
            navigationController.popViewController(animated: true)
        } else {
            dismiss(animated: true)
        }
    }

    @objc private func handleRecharge() {
        guard let selectedPackage else {
            showToast(title: "Recharge", message: "Select a package first.")
            return
        }
        guard let userID = currentUserID else {
            showToast(title: "Recharge", message: "User information is unavailable.")
            return
        }

        rechargeButton.isEnabled = false
        showLoading(message: "Processing purchase...")
        StoreKitPurchaseManager.shared.purchase(productID: selectedPackage.productID) { [weak self] result in
            guard let self else { return }
            self.hideLoading()
            self.rechargeButton.isEnabled = true

            switch result {
            case let .success(productID):
                guard productID == selectedPackage.productID else {
                    self.showToast(title: "Recharge", message: "The purchased product does not match the selected package.")
                    return
                }
                do {
                    let balance = try self.balanceStore.add(selectedPackage.amount, for: userID)
                    self.balanceValueLabel.text = "\(balance)"
                    self.showToast(title: "Recharge", message: "\(selectedPackage.amount) diamonds added.")
                } catch {
                    self.showToast(title: "Recharge", message: error.localizedDescription)
                }
            case let .failure(error):
                guard (error as? StoreKitPurchaseError) != .cancelled else { return }
                self.showToast(title: "Recharge", message: error.localizedDescription)
            }
        }
    }

    private var currentUserID: UUID? {
        session.currentUser?.id ?? session.persistedUserID
    }

    private func refreshBalance() {
        guard let userID = currentUserID else {
            balanceValueLabel.text = "0"
            return
        }
        balanceValueLabel.text = "\((try? balanceStore.balance(for: userID)) ?? 100)"
    }
}

extension MyDiamondsViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let package = dataSource?.itemIdentifier(for: indexPath) else { return }
        selectedPackage = package
        var snapshot = dataSource?.snapshot() ?? NSDiffableDataSourceSnapshot<Int, DiamondPackage>()
        snapshot.reloadItems(snapshot.itemIdentifiers)
        dataSource?.apply(snapshot, animatingDifferences: false)
    }
}

private final class DiamondPackageCell: UICollectionViewCell {
    static let reuseIdentifier = "DiamondPackageCell"

    private let iconImageView = UIImageView(image: UIImage(named: "image"))
    private let amountLabel = UILabel()
    private let priceLabel = UILabel()
    private let radioView = UIImageView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(with package: DiamondPackage, isSelected: Bool) {
        amountLabel.text = "\(package.amount)"
        priceLabel.text = package.price
        contentView.backgroundColor = isSelected
            ? UIColor(red: 0.69, green: 0.58, blue: 1.0, alpha: 1)
            : .white
        amountLabel.textColor = isSelected ? .white : .black
        priceLabel.textColor = isSelected ? .white : .black
        radioView.image = UIImage(named: isSelected ? "select_dia" : "select_dia_un")
    }

    private func setupView() {
        contentView.layer.cornerRadius = 20
        contentView.layer.masksToBounds = true

        iconImageView.contentMode = .scaleAspectFit

        amountLabel.font = .monospacedSystemFont(ofSize: 16, weight: .bold)
        amountLabel.adjustsFontSizeToFitWidth = true
        amountLabel.minimumScaleFactor = 0.72

        priceLabel.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        priceLabel.adjustsFontSizeToFitWidth = true
        priceLabel.minimumScaleFactor = 0.72
        priceLabel.textAlignment = .right

        radioView.contentMode = .scaleAspectFit

        contentView.addSubview(iconImageView)
        contentView.addSubview(amountLabel)
        contentView.addSubview(priceLabel)
        contentView.addSubview(radioView)

        iconImageView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(16)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(40)
        }

        amountLabel.snp.makeConstraints { make in
            make.leading.equalTo(iconImageView.snp.trailing).offset(8)
            make.centerY.equalToSuperview()
            make.trailing.lessThanOrEqualTo(priceLabel.snp.leading).offset(-16)
        }

        radioView.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-10)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(16)
        }

        priceLabel.snp.makeConstraints { make in
            make.trailing.equalTo(radioView.snp.leading).offset(-8)
            make.centerY.equalToSuperview()
            make.width.greaterThanOrEqualTo(72)
        }
    }
}

private final class GradientView: UIView {
    var startColor = UIColor.white {
        didSet { updateGradient() }
    }

    var endColor = UIColor.white {
        didSet { updateGradient() }
    }

    override class var layerClass: AnyClass {
        CAGradientLayer.self
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        updateGradient()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func updateGradient() {
        guard let gradientLayer = layer as? CAGradientLayer else { return }
        gradientLayer.colors = [startColor.cgColor, UIColor.white.cgColor, endColor.cgColor]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
    }
}
