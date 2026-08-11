import PhotosUI
import SnapKit
import UIKit

@MainActor
final class TrilyPostComposerViewController: UIViewController {
    private enum Theme: Int, CaseIterable {
        case snap
        case tip
        case tale

        var title: String {
            switch self {
            case .snap:
                return "Snap"
            case .tip:
                return "Tip"
            case .tale:
                return "Tale"
            }
        }
    }

    private let session: AppSession
    private let entryRepository: EntryRepository
    private let onEntryCreated: () -> Void
    private let backgroundImageView = UIImageView(image: UIImage(named: "trily_page_background"))
    private let navigationBar = AppNavigationBar()
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let textContainerView = UIView()
    private let textView = UITextView()
    private let placeholderLabel = UILabel()
    private let countLabel = UILabel()
    private let themeTitleLabel = UILabel()
    private let themeStackView = UIStackView()
    private let uploadTitleLabel = UILabel()
    private lazy var imageCollectionView = UICollectionView(
        frame: .zero,
        collectionViewLayout: makeImagePickerLayout()
    )
    private let releaseButton = UIButton(type: .custom)

    private var themeButtons: [UIButton] = []
    private var selectedTheme: Theme = .snap
    private var selectedImages: [UIImage] = []
    private var pendingImageProviders: [NSItemProvider] = []
    private let textLimit = 150
    private let imageLimit = 3
    private let accentColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1)

    init(
        session: AppSession,
        entryRepository: EntryRepository,
        onEntryCreated: @escaping () -> Void
    ) {
        self.session = session
        self.entryRepository = entryRepository
        self.onEntryCreated = onEntryCreated
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
        updateTextState()
        updateThemeButtons()
        updateImagePicker()
    }

    private func setupView() {
        view.backgroundColor = .white
        setupBackground()
        setupBackButton()
        setupScrollView()
        setupTextBox()
        setupTheme()
        setupUpload()
        setupReleaseButton()
        setupKeyboardDismissal()
    }

    private func setupBackground() {
        backgroundImageView.contentMode = .scaleAspectFill
        backgroundImageView.clipsToBounds = true

        view.addSubview(backgroundImageView)
        backgroundImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    private func setupBackButton() {
        navigationBar.configure(
            title: "",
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

    private func setupScrollView() {
        scrollView.backgroundColor = .clear
        scrollView.showsVerticalScrollIndicator = false
        scrollView.alwaysBounceVertical = true
        scrollView.keyboardDismissMode = .interactive
        scrollView.contentInsetAdjustmentBehavior = .never

        view.addSubview(scrollView)
        scrollView.addSubview(contentView)

        scrollView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-126)
        }

        contentView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.width.equalTo(scrollView)
        }
    }

    private func setupTextBox() {
        textContainerView.backgroundColor = UIColor.white.withAlphaComponent(0.34)
        textContainerView.layer.cornerRadius = 20
        textContainerView.layer.borderWidth = 1
        textContainerView.layer.borderColor = accentColor.cgColor

        textView.backgroundColor = .clear
        textView.delegate = self
        textView.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        textView.textColor = .black
        textView.tintColor = .black
        textView.textContainerInset = UIEdgeInsets(top: 16, left: 12, bottom: 30, right: 12)
        textView.textContainer.lineFragmentPadding = 0
        textView.addKeyboardDoneButton()

        placeholderLabel.text = "Please enter"
        placeholderLabel.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        placeholderLabel.textColor = .black

        countLabel.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        countLabel.textColor = .black
        countLabel.textAlignment = .right

        contentView.addSubview(textContainerView)
        textContainerView.addSubview(textView)
        textContainerView.addSubview(placeholderLabel)
        textContainerView.addSubview(countLabel)

        textContainerView.snp.makeConstraints { make in
            make.leading.equalTo(contentView.safeAreaLayoutGuide).offset(20)
            make.trailing.equalTo(contentView.safeAreaLayoutGuide).offset(-20)
            make.top.equalToSuperview().offset(16)
            make.height.equalTo(174)
        }

        textView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        placeholderLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(12)
            make.top.equalToSuperview().offset(16)
        }

        countLabel.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-10)
            make.bottom.equalToSuperview().offset(-16)
        }
    }

    private func setupTheme() {
        themeTitleLabel.text = "Theme"
        themeTitleLabel.font = .monospacedSystemFont(ofSize: 20, weight: .bold)
        themeTitleLabel.textColor = .black

        themeStackView.axis = .horizontal
        themeStackView.distribution = .fillEqually
        themeStackView.spacing = 10

        themeButtons = Theme.allCases.map { theme in
            let button = UIButton(type: .custom)
            button.tag = theme.rawValue
            button.setTitle(theme.title, for: .normal)
            button.titleLabel?.font = .monospacedSystemFont(ofSize: 18, weight: .regular)
            button.layer.cornerRadius = 22
            button.layer.borderWidth = 1
            button.layer.borderColor = accentColor.cgColor
            button.addTarget(self, action: #selector(selectTheme(_:)), for: .touchUpInside)
            themeStackView.addArrangedSubview(button)
            return button
        }

        contentView.addSubview(themeTitleLabel)
        contentView.addSubview(themeStackView)

        themeTitleLabel.snp.makeConstraints { make in
            make.leading.equalTo(textContainerView)
            make.top.equalTo(textContainerView.snp.bottom).offset(28)
        }

        themeStackView.snp.makeConstraints { make in
            make.leading.equalTo(textContainerView)
            make.trailing.equalTo(textContainerView).offset(-30)
            make.top.equalTo(themeTitleLabel.snp.bottom).offset(17)
            make.height.equalTo(44)
        }
    }

    private func setupUpload() {
        uploadTitleLabel.font = .monospacedSystemFont(ofSize: 20, weight: .bold)
        uploadTitleLabel.textColor = .black

        imageCollectionView.backgroundColor = .clear
        imageCollectionView.showsHorizontalScrollIndicator = false
        imageCollectionView.alwaysBounceHorizontal = false
        imageCollectionView.dataSource = self
        imageCollectionView.delegate = self
        imageCollectionView.register(
            ReleaseImagePickerCell.self,
            forCellWithReuseIdentifier: ReleaseImagePickerCell.reuseIdentifier
        )

        contentView.addSubview(uploadTitleLabel)
        contentView.addSubview(imageCollectionView)

        uploadTitleLabel.snp.makeConstraints { make in
            make.leading.equalTo(textContainerView)
            make.top.equalTo(themeStackView.snp.bottom).offset(28)
        }

        imageCollectionView.snp.makeConstraints { make in
            make.leading.trailing.equalTo(textContainerView)
            make.top.equalTo(uploadTitleLabel.snp.bottom).offset(16)
            make.height.equalTo(110)
            make.bottom.equalToSuperview().offset(-32)
        }
    }

    private func setupReleaseButton() {
        releaseButton.setTitle("Release", for: .normal)
        releaseButton.setTitleColor(.black, for: .normal)
        releaseButton.titleLabel?.font = .monospacedSystemFont(ofSize: 20, weight: .bold)
        releaseButton.backgroundColor = accentColor
        releaseButton.layer.cornerRadius = 31
        releaseButton.layer.borderWidth = 1
        releaseButton.layer.borderColor = UIColor.white.withAlphaComponent(0.45).cgColor
        releaseButton.layer.shadowColor = accentColor.cgColor
        releaseButton.layer.shadowOpacity = 0.42
        releaseButton.layer.shadowOffset = .zero
        releaseButton.layer.shadowRadius = 9
        releaseButton.addTarget(self, action: #selector(releaseImage), for: .touchUpInside)

        view.addSubview(releaseButton)
        releaseButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.leading.greaterThanOrEqualTo(view.safeAreaLayoutGuide).offset(48)
            make.trailing.lessThanOrEqualTo(view.safeAreaLayoutGuide).offset(-48)
            make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-20)
            make.width.equalTo(228).priority(.high)
            make.height.equalTo(62)
        }
    }

    private func setupKeyboardDismissal() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false
        tapGesture.delegate = self
        view.addGestureRecognizer(tapGesture)
    }

    private func updateTextState() {
        let count = textView.text.count
        placeholderLabel.isHidden = count > 0
        countLabel.text = "\(count)/\(textLimit)"
    }

    private func updateThemeButtons() {
        for button in themeButtons {
            let isSelected = button.tag == selectedTheme.rawValue
            button.setTitleColor(.black, for: .normal)
            button.backgroundColor = isSelected ? accentColor : UIColor.white.withAlphaComponent(0.24)
        }
    }

    private func updateImagePicker() {
        uploadTitleLabel.text = "Upload (Pic)"
        imageCollectionView.reloadData()
    }

    private func makeImagePickerLayout() -> UICollectionViewLayout {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.itemSize = CGSize(width: 110, height: 110)
        layout.minimumLineSpacing = 10
        layout.minimumInteritemSpacing = 10
        return layout
    }

    @objc private func handleBack() {
        navigationController?.popViewController(animated: true)
    }

    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }

    @objc private func selectTheme(_ sender: UIButton) {
        guard let theme = Theme(rawValue: sender.tag) else { return }
        selectedTheme = theme
        updateThemeButtons()
    }

    @objc private func selectImage() {
        guard selectedImages.count < imageLimit else {
            showToast(title: "Upload", note: "You can upload up to three images.")
            return
        }

        var configuration = PHPickerConfiguration(photoLibrary: .shared())
        configuration.filter = .images
        configuration.selectionLimit = imageLimit - selectedImages.count
        configuration.preferredAssetRepresentationMode = .current

        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = self
        present(picker, animated: true)
    }

    @objc private func releaseImage() {
        let content = textView.text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !content.isEmpty else {
            showToast(title: "Release", note: "Please enter content.")
            return
        }

        guard !selectedImages.isEmpty else {
            showToast(title: "Release", note: "Please select at least one image.")
            return
        }

        guard let authorID = session.currentMember?.id else {
            showToast(title: "Release", note: "Please log in first.")
            return
        }

        performLoadingOperation(note: "Publishing...") { [weak self] in
            guard let self else { return }
            do {
                let imageFileNames = try selectedImages.map { image in
                    try LocalImageStore.saveSelectedImage(image)
                }
                let entry = try entryRepository.createDynamicEntry(
                    authorID: authorID,
                    theme: selectedTheme.title,
                    content: content,
                    imageFileNames: imageFileNames
                )
                NotificationCenter.default.post(name: .trilyEntryCreated, object: entry)
                onEntryCreated()
                navigationController?.popViewController(animated: true)
                showToast(title: "Release", note: "Upload successful.")
            } catch {
                showToast(title: "Release", note: "Failed to save the image. Please try again.")
            }
        }
    }

    private func loadSelectedImages(from providers: [NSItemProvider]) {
        pendingImageProviders = providers
        loadNextSelectedImage()
    }

    private func loadNextSelectedImage() {
        guard !pendingImageProviders.isEmpty else {
            hideLoading()
            updateImagePicker()
            return
        }

        let provider = pendingImageProviders.removeFirst()
        guard provider.canLoadObject(ofClass: UIImage.self) else {
            loadNextSelectedImage()
            return
        }

        provider.loadObject(ofClass: UIImage.self) { [weak self] object, _ in
            Task { @MainActor in
                guard let self else { return }
                if let image = object as? UIImage, self.selectedImages.count < self.imageLimit {
                    self.selectedImages.append(image)
                }
                self.loadNextSelectedImage()
            }
        }
    }
}

extension TrilyPostComposerViewController: UITextViewDelegate, UIGestureRecognizerDelegate {
    func textViewDidChange(_ textView: UITextView) {
        if textView.text.count > textLimit {
            textView.text = String(textView.text.prefix(textLimit))
        }
        updateTextState()
    }

    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        guard let touchedView = touch.view else { return true }
        return touchedView !== textView && !touchedView.isDescendant(of: textView)
    }
}

extension TrilyPostComposerViewController: PHPickerViewControllerDelegate {
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)

        guard !results.isEmpty else { return }

        showLoading(note: "Loading...")
        loadSelectedImages(from: results.map(\.itemProvider))
    }
}

extension TrilyPostComposerViewController: UICollectionViewDataSource, UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        selectedImages.count + (selectedImages.count < imageLimit ? 1 : 0)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: ReleaseImagePickerCell.reuseIdentifier,
            for: indexPath
        ) as? ReleaseImagePickerCell else {
            return UICollectionViewCell()
        }

        if indexPath.item < selectedImages.count {
            cell.configure(image: selectedImages[indexPath.item]) { [weak self, weak collectionView, weak cell] in
                guard
                    let self,
                    let collectionView,
                    let cell,
                    let currentIndexPath = collectionView.indexPath(for: cell),
                    selectedImages.indices.contains(currentIndexPath.item)
                else { return }
                selectedImages.remove(at: currentIndexPath.item)
                updateImagePicker()
            }
        } else {
            cell.configureAsAddButton()
        }
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        collectionView.deselectItem(at: indexPath, animated: true)
        guard indexPath.item == selectedImages.count, selectedImages.count < imageLimit else { return }
        selectImage()
    }
}

private final class ReleaseImagePickerCell: UICollectionViewCell {
    static let reuseIdentifier = "ReleaseImagePickerCell"

    private let imageView = UIImageView()
    private let addIconImageView = UIImageView()
    private let deleteButton = UIButton(type: .custom)
    private var onDelete: (() -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        imageView.image = nil
        onDelete = nil
    }

    func configure(image: UIImage, onDelete: @escaping () -> Void) {
        imageView.image = image
        imageView.isHidden = false
        addIconImageView.isHidden = true
        deleteButton.isHidden = false
        self.onDelete = onDelete
    }

    func configureAsAddButton() {
        imageView.image = nil
        imageView.isHidden = true
        addIconImageView.isHidden = false
        deleteButton.isHidden = true
        onDelete = nil
    }

    private func setupView() {
        let accentColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1)
        contentView.backgroundColor = UIColor.white.withAlphaComponent(0.30)
        contentView.layer.cornerRadius = 22
        contentView.layer.borderWidth = 1
        contentView.layer.borderColor = accentColor.cgColor
        contentView.clipsToBounds = true

        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true

        addIconImageView.image = UIImage(systemName: "camera")
        addIconImageView.tintColor = .black
        addIconImageView.contentMode = .scaleAspectFit

        let deleteIconImage = UIImage(
            systemName: "xmark",
            withConfiguration: UIImage.SymbolConfiguration(pointSize: 10, weight: .bold)
        )
        deleteButton.setImage(deleteIconImage, for: .normal)
        deleteButton.tintColor = .black
        deleteButton.backgroundColor = .white
        deleteButton.layer.cornerRadius = 11
        deleteButton.addTarget(self, action: #selector(deleteImage), for: .touchUpInside)

        contentView.addSubview(imageView)
        contentView.addSubview(addIconImageView)
        contentView.addSubview(deleteButton)

        imageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        addIconImageView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.height.equalTo(28)
        }

        deleteButton.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(6)
            make.trailing.equalToSuperview().offset(-6)
            make.width.height.equalTo(22)
        }
    }

    @objc private func deleteImage() {
        onDelete?()
    }
}
