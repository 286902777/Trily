import SnapKit
import UIKit

@MainActor
final class TrilyReportFormViewController: UIViewController {
    private let backgroundImageView = UIImageView(image: UIImage(named: "trily_page_background"))
    private let navigationBar = AppNavigationBar()
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private lazy var collectionView = UICollectionView(frame: .zero, collectionViewLayout: makeReasonsLayout())
    private let emptyView = TEmptyView()
    private let descriptionTitleLabel = UILabel()
    private let descriptionContainerView = UIView()
    private let descriptionTextView = UITextView()
    private let placeholderLabel = UILabel()
    private let countLabel = UILabel()
    private let submitButton = UIButton(type: .custom)

    private let textLimit = 150
    private var selectedReasonIndexes: Set<Int> = [0]
    private let reasons = [
        "Harassment",
        "Malicious\nfraud",
        "Pornography",
        "Malicious\ninsults",
        "False\nInformation"
    ]

    override var preferredStatusBarStyle: UIStatusBarStyle {
        .darkContent
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
        updateDescriptionState()
    }

    private func setupView() {
        view.backgroundColor = .white
        setupBackground()
        setupNavigation()
        setupSubmitButton()
        setupScrollableContent()
        setupReasons()
        setupEmptyView()
        setupDescription()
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

    private func setupNavigation() {
        navigationBar.configure(
            title: "",
            showsBackButton: true,
            style: .lightTitle,
            onBack: { [weak self] in
                self?.close()
            }
        )

        view.addSubview(navigationBar)
        navigationBar.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.top.equalTo(view.safeAreaLayoutGuide).offset(12)
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-20)
        }
    }

    private func setupScrollableContent() {
        scrollView.backgroundColor = .clear
        scrollView.showsVerticalScrollIndicator = false
        scrollView.alwaysBounceVertical = true
        scrollView.keyboardDismissMode = .interactive

        view.addSubview(scrollView)
        scrollView.addSubview(contentView)

        scrollView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom).offset(16)
            make.bottom.equalTo(submitButton.snp.top).offset(-24)
        }

        contentView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.width.equalTo(scrollView)
        }
    }

    private func setupReasons() {
        collectionView.backgroundColor = .clear
        collectionView.isScrollEnabled = false
        collectionView.showsVerticalScrollIndicator = false
        collectionView.dataSource = self
        collectionView.delegate = self
        collectionView.register(ReportReasonCell.self, forCellWithReuseIdentifier: ReportReasonCell.reuseIdentifier)

        contentView.addSubview(collectionView)
        collectionView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(20)
            make.top.equalToSuperview()
            make.height.equalTo(375)
        }
    }

    private func setupEmptyView() {
        contentView.addSubview(emptyView)
        emptyView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.top.bottom.equalTo(collectionView)
        }
    }

    private func updateEmptyState() {
        let isEmpty = reasons.isEmpty
        emptyView.isHidden = !isEmpty
        collectionView.isHidden = isEmpty
    }

    private func setupDescription() {
        descriptionTitleLabel.text = "Supplementary description"
        descriptionTitleLabel.font = .monospacedSystemFont(ofSize: 20, weight: .bold)
        descriptionTitleLabel.textColor = .black
        descriptionTitleLabel.adjustsFontSizeToFitWidth = true
        descriptionTitleLabel.minimumScaleFactor = 0.72

        descriptionContainerView.backgroundColor = UIColor.white.withAlphaComponent(0.34)
        descriptionContainerView.layer.cornerRadius = 20
        descriptionContainerView.layer.borderWidth = 1
        descriptionContainerView.layer.borderColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1).cgColor
        descriptionContainerView.layer.masksToBounds = true

        descriptionTextView.backgroundColor = .clear
        descriptionTextView.delegate = self
        descriptionTextView.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        descriptionTextView.textColor = .black
        descriptionTextView.tintColor = .black
        descriptionTextView.textContainerInset = UIEdgeInsets(top: 24, left: 16, bottom: 24, right: 16)
        descriptionTextView.textContainer.lineFragmentPadding = 0
        descriptionTextView.addKeyboardDoneButton()

        placeholderLabel.text = "Supplementary description (optional)"
        placeholderLabel.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        placeholderLabel.textColor = UIColor.black.withAlphaComponent(0.34)
        placeholderLabel.numberOfLines = 1
        placeholderLabel.adjustsFontSizeToFitWidth = true
        placeholderLabel.minimumScaleFactor = 0.72

        countLabel.font = .monospacedSystemFont(ofSize: 16, weight: .regular)
        countLabel.textColor = UIColor.black.withAlphaComponent(0.34)
        countLabel.textAlignment = .right

        contentView.addSubview(descriptionTitleLabel)
        contentView.addSubview(descriptionContainerView)
        descriptionContainerView.addSubview(descriptionTextView)
        descriptionContainerView.addSubview(placeholderLabel)
        descriptionContainerView.addSubview(countLabel)

        descriptionTitleLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(20)
            make.trailing.lessThanOrEqualToSuperview().offset(-20)
            make.top.equalTo(collectionView.snp.bottom).offset(36)
        }

        descriptionContainerView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(20)
            make.top.equalTo(descriptionTitleLabel.snp.bottom).offset(8)
            make.height.equalTo(104)
            make.bottom.equalToSuperview().offset(-24)
        }

        descriptionTextView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        placeholderLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(16)
            make.trailing.equalToSuperview().offset(-16)
            make.top.equalToSuperview().offset(25)
        }

        countLabel.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-17)
            make.bottom.equalToSuperview().offset(-19)
        }
    }

    private func setupSubmitButton() {
        submitButton.setTitle("Submit", for: .normal)
        submitButton.setTitleColor(.black, for: .normal)
        submitButton.titleLabel?.font = .monospacedSystemFont(ofSize: 20, weight: .bold)
        submitButton.backgroundColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1)
        submitButton.layer.cornerRadius = 31
        submitButton.layer.borderWidth = 1
        submitButton.layer.borderColor = UIColor.white.withAlphaComponent(0.45).cgColor
        submitButton.layer.shadowColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1).cgColor
        submitButton.layer.shadowOpacity = 0.30
        submitButton.layer.shadowOffset = .zero
        submitButton.layer.shadowRadius = 10
        submitButton.addTarget(self, action: #selector(submitReport), for: .touchUpInside)

        view.addSubview(submitButton)
        submitButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.leading.greaterThanOrEqualTo(view.safeAreaLayoutGuide).offset(48)
            make.trailing.lessThanOrEqualTo(view.safeAreaLayoutGuide).offset(-48)
            make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-18)
            make.width.equalTo(230).priority(.high)
            make.height.equalTo(62)
        }
    }

    private func makeReasonsLayout() -> UICollectionViewLayout {
        let itemSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1),
            heightDimension: .fractionalHeight(1)
        )
        let item = NSCollectionLayoutItem(layoutSize: itemSize)

        let groupSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1),
            heightDimension: .absolute(115)
        )
        let group = NSCollectionLayoutGroup.horizontal(layoutSize: groupSize, subitem: item, count: 2)
        group.interItemSpacing = .fixed(8)

        let section = NSCollectionLayoutSection(group: group)
        section.interGroupSpacing = 15
        return UICollectionViewCompositionalLayout(section: section)
    }

    private func updateDescriptionState() {
        let count = descriptionTextView.text.count
        placeholderLabel.isHidden = count > 0
        countLabel.text = "\(count)/\(textLimit)"
    }

    @objc private func submitReport() {
        let selectedReasons = selectedReasonIndexes
            .sorted()
            .map { reasons[$0].replacingOccurrences(of: "\n", with: " ") }
            .joined(separator: ", ")

        submitButton.isEnabled = false
        showLoading(note: "Submitting report...")
        DispatchQueue.main.asyncAfter(deadline: .now() + Double.random(in: 1...2)) { [weak self] in
            guard let self else { return }
            hideLoading()
            submitButton.isEnabled = true
            showToast(title: "Report submitted", note: selectedReasons.isEmpty ? "No reason selected" : selectedReasons)
            close()
        }
    }

    private func close() {
        guard let navigationController else {
            dismiss(animated: true)
            return
        }

        if navigationController.viewControllers.first === self {
            navigationController.dismiss(animated: true)
        } else {
            navigationController.popViewController(animated: true)
        }
    }
}

extension TrilyReportFormViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        reasons.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: ReportReasonCell.reuseIdentifier,
            for: indexPath
        ) as? ReportReasonCell else {
            return UICollectionViewCell()
        }
        cell.configure(title: reasons[indexPath.item], isSelected: selectedReasonIndexes.contains(indexPath.item))
        return cell
    }
}

extension TrilyReportFormViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if selectedReasonIndexes.contains(indexPath.item) {
            selectedReasonIndexes.remove(indexPath.item)
        } else {
            selectedReasonIndexes.insert(indexPath.item)
        }
        collectionView.reloadItems(at: [indexPath])
    }
}

extension TrilyReportFormViewController: UITextViewDelegate {
    func textViewDidChange(_ textView: UITextView) {
        if textView.text.count > textLimit {
            textView.text = String(textView.text.prefix(textLimit))
        }
        updateDescriptionState()
    }
}

@MainActor
private final class ReportReasonCell: UICollectionViewCell {
    static let reuseIdentifier = "ReportReasonCell"

    private let titleLabel = UILabel()
    private let cornerView = UIView()
    private let checkmarkImageView = UIImageView(image: UIImage(systemName: "checkmark"))

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        titleLabel.text = nil
    }

    func configure(title: String, isSelected: Bool) {
        titleLabel.text = title
        cornerView.backgroundColor = isSelected
            ? UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1)
            : UIColor.black.withAlphaComponent(0.12)
        checkmarkImageView.isHidden = !isSelected
    }

    private func setupView() {
        contentView.backgroundColor = UIColor.white.withAlphaComponent(0.34)
        contentView.layer.cornerRadius = 22
        contentView.layer.borderWidth = 1
        contentView.layer.borderColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1).cgColor
        contentView.layer.masksToBounds = true

        titleLabel.font = .monospacedSystemFont(ofSize: 17, weight: .regular)
        titleLabel.textColor = .black
        titleLabel.numberOfLines = 2

        cornerView.layer.cornerRadius = 12
        cornerView.layer.maskedCorners = [.layerMinXMinYCorner]
        cornerView.layer.masksToBounds = true

        checkmarkImageView.tintColor = .black
        checkmarkImageView.contentMode = .scaleAspectFit

        contentView.addSubview(titleLabel)
        contentView.addSubview(cornerView)
        cornerView.addSubview(checkmarkImageView)

        titleLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(14)
            make.trailing.lessThanOrEqualToSuperview().offset(-14)
            make.top.equalToSuperview().offset(18)
        }

        cornerView.snp.makeConstraints { make in
            make.trailing.bottom.equalToSuperview()
            make.width.height.equalTo(40)
        }

        checkmarkImageView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.height.equalTo(26)
        }
    }
}
