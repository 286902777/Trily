import SnapKit
import UIKit

nonisolated private struct DiamondPackage: Hashable, Sendable {
    let amount: Int
    let price: String
}

@MainActor
final class MyDiamondsViewController: UIViewController {
    private let backgroundImageView = UIImageView(image: UIImage(named: "c_bg"))
    private let backButton = UIButton(type: .system)
    private let titleLabel = UILabel()
    private let balanceShadowView = UIView()
    private let balanceCardView = GradientView()
    private let balanceTitleLabel = UILabel()
    private let balanceIconView = UIImageView(image: UIImage(named: "image"))
    private let balanceValueLabel = UILabel()
    private let balanceArtImageView = UIImageView(image: UIImage(named: "image_01"))
    private lazy var collectionView = UICollectionView(frame: .zero, collectionViewLayout: makeLayout())
    private let rechargeButton = UIButton(type: .system)

    private let packages: [DiamondPackage] = [
        DiamondPackage(amount: 400, price: "$0.99"),
        DiamondPackage(amount: 800, price: "$1.99"),
        DiamondPackage(amount: 2190, price: "$3.99"),
        DiamondPackage(amount: 2450, price: "$4.99"),
        DiamondPackage(amount: 3950, price: "$8.99"),
        DiamondPackage(amount: 5150, price: "$9.99"),
        DiamondPackage(amount: 10800, price: "$19.99")
    ]

    private var selectedPackage: DiamondPackage?
    private var dataSource: UICollectionViewDiffableDataSource<Int, DiamondPackage>?

    override var preferredStatusBarStyle: UIStatusBarStyle {
        .lightContent
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        selectedPackage = packages.first
        setupView()
        applySnapshot()
    }

    private func setupView() {
        view.backgroundColor = .black
        setupBackground()
        setupHeader()
        setupBalanceCard()
        setupCollectionView()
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
        backButton.setImage(UIImage(systemName: "arrow.left"), for: .normal)
        backButton.tintColor = .white
        backButton.backgroundColor = UIColor.white.withAlphaComponent(0.26)
        backButton.layer.cornerRadius = 35
        backButton.layer.borderWidth = 1
        backButton.layer.borderColor = UIColor.white.withAlphaComponent(0.2).cgColor
        backButton.addTarget(self, action: #selector(handleBack), for: .touchUpInside)

        titleLabel.text = "My diamonds"
        titleLabel.font = .monospacedSystemFont(ofSize: 34, weight: .bold)
        titleLabel.textColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1)
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.72

        view.addSubview(backButton)
        view.addSubview(titleLabel)

        backButton.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.top.equalTo(view.safeAreaLayoutGuide).offset(27)
            make.width.height.equalTo(70)
        }

        titleLabel.snp.makeConstraints { make in
            make.leading.equalTo(backButton.snp.trailing).offset(41)
            make.centerY.equalTo(backButton)
            make.trailing.lessThanOrEqualTo(view.safeAreaLayoutGuide).offset(-20)
        }
    }

    private func setupBalanceCard() {
        balanceShadowView.backgroundColor = UIColor.white.withAlphaComponent(0.18)
        balanceShadowView.layer.cornerRadius = 29
        balanceShadowView.layer.shadowColor = UIColor.white.cgColor
        balanceShadowView.layer.shadowOpacity = 0.20
        balanceShadowView.layer.shadowOffset = CGSize(width: 0, height: 0)
        balanceShadowView.layer.shadowRadius = 10

        balanceCardView.layer.cornerRadius = 25
        balanceCardView.layer.masksToBounds = true
        balanceCardView.startColor = UIColor(red: 0.94, green: 1.0, blue: 0.58, alpha: 1)
        balanceCardView.endColor = UIColor(red: 1.0, green: 0.90, blue: 1.0, alpha: 1)

        balanceTitleLabel.text = "My diamonds"
        balanceTitleLabel.font = .monospacedSystemFont(ofSize: 29, weight: .bold)
        balanceTitleLabel.textColor = .black
        balanceTitleLabel.adjustsFontSizeToFitWidth = true
        balanceTitleLabel.minimumScaleFactor = 0.72

        balanceIconView.contentMode = .scaleAspectFit
        balanceValueLabel.text = "100"
        balanceValueLabel.font = .monospacedSystemFont(ofSize: 36, weight: .regular)
        balanceValueLabel.textColor = .black

        balanceArtImageView.contentMode = .scaleAspectFit

        view.addSubview(balanceShadowView)
        balanceShadowView.addSubview(balanceCardView)
        balanceCardView.addSubview(balanceTitleLabel)
        balanceCardView.addSubview(balanceIconView)
        balanceCardView.addSubview(balanceValueLabel)
        balanceCardView.addSubview(balanceArtImageView)

        balanceShadowView.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-20)
            make.top.equalTo(backButton.snp.bottom).offset(39)
            make.height.equalTo(122)
        }

        balanceCardView.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(UIEdgeInsets(top: 10, left: 10, bottom: 10, right: 10))
        }

        balanceTitleLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(19)
            make.top.equalToSuperview().offset(21)
            make.trailing.lessThanOrEqualTo(balanceArtImageView.snp.leading).offset(-8)
        }

        balanceIconView.snp.makeConstraints { make in
            make.leading.equalTo(balanceTitleLabel).offset(10)
            make.top.equalTo(balanceTitleLabel.snp.bottom).offset(25)
            make.width.height.equalTo(44)
        }

        balanceValueLabel.snp.makeConstraints { make in
            make.leading.equalTo(balanceIconView.snp.trailing).offset(48)
            make.centerY.equalTo(balanceIconView)
        }

        balanceArtImageView.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-24)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(132)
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
            make.top.equalTo(balanceShadowView.snp.bottom).offset(52)
            make.bottom.equalToSuperview()
        }
    }

    private func setupRechargeButton() {
        rechargeButton.setTitle("Recharge", for: .normal)
        rechargeButton.setTitleColor(.black, for: .normal)
        rechargeButton.titleLabel?.font = .monospacedSystemFont(ofSize: 30, weight: .bold)
        rechargeButton.backgroundColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1)
        rechargeButton.layer.cornerRadius = 38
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
            make.width.equalTo(288)
            make.height.equalTo(76)
            make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-18)
        }
    }

    private func makeLayout() -> UICollectionViewLayout {
        let itemSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1),
            heightDimension: .absolute(82)
        )
        let item = NSCollectionLayoutItem(layoutSize: itemSize)
        let group = NSCollectionLayoutGroup.vertical(layoutSize: itemSize, subitems: [item])
        let section = NSCollectionLayoutSection(group: group)
        section.interGroupSpacing = 16
        section.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 20, bottom: 120, trailing: 20)
        return UICollectionViewCompositionalLayout(section: section)
    }

    private func applySnapshot() {
        var snapshot = NSDiffableDataSourceSnapshot<Int, DiamondPackage>()
        snapshot.appendSections([0])
        snapshot.appendItems(packages)
        dataSource?.apply(snapshot, animatingDifferences: false)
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
        showToast(title: "Recharge", message: "\(selectedPackage.amount) diamonds will be added later.")
    }
}

extension MyDiamondsViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let package = dataSource?.itemIdentifier(for: indexPath) else { return }
        selectedPackage = package
        applySnapshot()
    }
}

private final class DiamondPackageCell: UICollectionViewCell {
    static let reuseIdentifier = "DiamondPackageCell"

    private let iconImageView = UIImageView(image: UIImage(named: "image"))
    private let amountLabel = UILabel()
    private let priceLabel = UILabel()
    private let radioView = UIView()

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
        radioView.backgroundColor = isSelected ? .clear : .black
        radioView.layer.borderWidth = isSelected ? 5 : 0
        radioView.layer.borderColor = UIColor.white.cgColor
    }

    private func setupView() {
        contentView.layer.cornerRadius = 35
        contentView.layer.masksToBounds = true

        iconImageView.contentMode = .scaleAspectFit

        amountLabel.font = .monospacedSystemFont(ofSize: 25, weight: .bold)
        amountLabel.adjustsFontSizeToFitWidth = true
        amountLabel.minimumScaleFactor = 0.72

        priceLabel.font = .monospacedSystemFont(ofSize: 23, weight: .regular)
        priceLabel.adjustsFontSizeToFitWidth = true
        priceLabel.minimumScaleFactor = 0.72

        radioView.layer.cornerRadius = 11
        radioView.layer.masksToBounds = true

        contentView.addSubview(iconImageView)
        contentView.addSubview(amountLabel)
        contentView.addSubview(priceLabel)
        contentView.addSubview(radioView)

        iconImageView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(43)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(42)
        }

        amountLabel.snp.makeConstraints { make in
            make.leading.equalTo(iconImageView.snp.trailing).offset(43)
            make.centerY.equalToSuperview()
            make.trailing.lessThanOrEqualTo(priceLabel.snp.leading).offset(-18)
        }

        radioView.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-23)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(22)
        }

        priceLabel.snp.makeConstraints { make in
            make.trailing.equalTo(radioView.snp.leading).offset(-23)
            make.centerY.equalToSuperview()
            make.width.greaterThanOrEqualTo(90)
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
