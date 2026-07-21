import PhotosUI
import SnapKit
import UniformTypeIdentifiers
import UIKit

@MainActor
final class ReleaseVideoViewController: UIViewController {
    private let session: AppSession
    private let entryRepository: EntryRepository
    private let onEntryCreated: () -> Void
    private let backgroundImageView = UIImageView(image: UIImage(named: "c_bg"))
    private let navigationBar = AppNavigationBar()
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let textContainerView = UIView()
    private let textView = UITextView()
    private let placeholderLabel = UILabel()
    private let countLabel = UILabel()
    private let uploadTitleLabel = UILabel()
    private let videoButton = UIButton(type: .custom)
    private let videoIconView = UIImageView(image: UIImage(systemName: "camera"))
    private let thumbnailImageView = UIImageView()
    private let themeTitleLabel = UILabel()
    private let themeContainerView = UIView()
    private let themeTextField = UITextField()
    private let releaseButton = UIButton(type: .custom)

    private var selectedVideoURL: URL?
    private var selectedVideoFileName: String?
    private let textLimit = 150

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
    }

    private func setupView() {
        view.backgroundColor = .black
        setupBackground()
        setupBackButton()
        setupScrollView()
        setupTextBox()
        setupUpload()
        setupTheme()
        setupReleaseButton()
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

    private func setupTextBox() {
        textContainerView.backgroundColor = UIColor(red: 0.10, green: 0.11, blue: 0.10, alpha: 0.93)
        textContainerView.layer.cornerRadius = 28
        textContainerView.layer.borderWidth = 1
        textContainerView.layer.borderColor = UIColor.white.withAlphaComponent(0.12).cgColor
        textContainerView.layer.shadowColor = UIColor.white.cgColor
        textContainerView.layer.shadowOpacity = 0.16
        textContainerView.layer.shadowOffset = CGSize(width: 0, height: 0)
        textContainerView.layer.shadowRadius = 8

        textView.backgroundColor = .clear
        textView.delegate = self
        textView.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        textView.textColor = .white
        textView.tintColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1)
        textView.textContainerInset = UIEdgeInsets(top: 28, left: 24, bottom: 38, right: 24)
        textView.textContainer.lineFragmentPadding = 0
        textView.addKeyboardDoneButton()

        placeholderLabel.text = "Please enter"
        placeholderLabel.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        placeholderLabel.textColor = .white

        countLabel.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        countLabel.textColor = .white
        countLabel.textAlignment = .right

        contentView.addSubview(textContainerView)
        textContainerView.addSubview(textView)
        textContainerView.addSubview(placeholderLabel)
        textContainerView.addSubview(countLabel)

        textContainerView.snp.makeConstraints { make in
            make.leading.equalTo(contentView.safeAreaLayoutGuide).offset(20)
            make.trailing.equalTo(contentView.safeAreaLayoutGuide).offset(-20)
            make.top.equalToSuperview().offset(50)
            make.height.equalTo(220)
        }

        textView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        placeholderLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(24)
            make.top.equalToSuperview().offset(29)
        }

        countLabel.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-22)
            make.bottom.equalToSuperview().offset(-26)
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

    private func setupUpload() {
        uploadTitleLabel.text = "Upload (video)"
        uploadTitleLabel.font = .monospacedSystemFont(ofSize: 20, weight: .bold)
        uploadTitleLabel.textColor = .white

        videoButton.backgroundColor = UIColor(red: 0.10, green: 0.11, blue: 0.10, alpha: 0.94)
        videoButton.layer.cornerRadius = 28
        videoButton.layer.borderWidth = 1
        videoButton.layer.borderColor = UIColor.white.withAlphaComponent(0.12).cgColor
        videoButton.layer.shadowColor = UIColor.white.cgColor
        videoButton.layer.shadowOpacity = 0.16
        videoButton.layer.shadowOffset = CGSize(width: 0, height: 0)
        videoButton.layer.shadowRadius = 8
        videoButton.clipsToBounds = true
        videoButton.addTarget(self, action: #selector(selectVideo), for: .touchUpInside)

        videoIconView.tintColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1)
        videoIconView.contentMode = .scaleAspectFit

        thumbnailImageView.contentMode = .scaleAspectFill
        thumbnailImageView.clipsToBounds = true
        thumbnailImageView.isHidden = true
        thumbnailImageView.isUserInteractionEnabled = false
        videoIconView.isUserInteractionEnabled = false

        contentView.addSubview(uploadTitleLabel)
        contentView.addSubview(videoButton)
        videoButton.addSubview(thumbnailImageView)
        videoButton.addSubview(videoIconView)

        uploadTitleLabel.snp.makeConstraints { make in
            make.leading.equalTo(textContainerView)
            make.top.equalTo(textContainerView.snp.bottom).offset(38)
        }

        videoButton.snp.makeConstraints { make in
            make.leading.equalTo(textContainerView)
            make.top.equalTo(uploadTitleLabel.snp.bottom).offset(30)
            make.width.height.equalTo(138)
        }

        thumbnailImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        videoIconView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.height.equalTo(42)
        }
    }

    private func setupTheme() {
        themeTitleLabel.text = "Theme"
        themeTitleLabel.font = .monospacedSystemFont(ofSize: 20, weight: .bold)
        themeTitleLabel.textColor = .white

        themeContainerView.backgroundColor = UIColor(red: 0.10, green: 0.11, blue: 0.10, alpha: 0.94)
        themeContainerView.layer.cornerRadius = 28
        themeContainerView.layer.borderWidth = 1
        themeContainerView.layer.borderColor = UIColor.white.withAlphaComponent(0.12).cgColor
        themeContainerView.layer.shadowColor = UIColor.white.cgColor
        themeContainerView.layer.shadowOpacity = 0.16
        themeContainerView.layer.shadowOffset = .zero
        themeContainerView.layer.shadowRadius = 8

        themeTextField.attributedPlaceholder = NSAttributedString(
            string: "Please enter",
            attributes: [
                .foregroundColor: UIColor.white,
                .font: UIFont.monospacedSystemFont(ofSize: 14, weight: .regular)
            ]
        )
        themeTextField.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        themeTextField.textColor = .white
        themeTextField.tintColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1)
        themeTextField.returnKeyType = .done
        themeTextField.autocapitalizationType = .words
        themeTextField.addTarget(self, action: #selector(finishThemeEditing), for: .editingDidEndOnExit)

        contentView.addSubview(themeTitleLabel)
        contentView.addSubview(themeContainerView)
        themeContainerView.addSubview(themeTextField)

        themeTitleLabel.snp.makeConstraints { make in
            make.leading.equalTo(textContainerView)
            make.top.equalTo(videoButton.snp.bottom).offset(34)
        }

        themeContainerView.snp.makeConstraints { make in
            make.leading.trailing.equalTo(textContainerView)
            make.top.equalTo(themeTitleLabel.snp.bottom).offset(26)
            make.height.equalTo(72)
            make.bottom.equalToSuperview().offset(-32)
        }

        themeTextField.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(20)
            make.centerY.equalToSuperview()
        }
    }

    private func setupReleaseButton() {
        releaseButton.setTitle("Release", for: .normal)
        releaseButton.setTitleColor(.black, for: .normal)
        releaseButton.titleLabel?.font = .monospacedSystemFont(ofSize: 20, weight: .bold)
        releaseButton.backgroundColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1)
        releaseButton.layer.cornerRadius = 31
        releaseButton.layer.borderWidth = 1
        releaseButton.layer.borderColor = UIColor.white.withAlphaComponent(0.45).cgColor
        releaseButton.addTarget(self, action: #selector(releaseVideo), for: .touchUpInside)

        view.addSubview(releaseButton)
        releaseButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.leading.greaterThanOrEqualTo(view.safeAreaLayoutGuide).offset(48)
            make.trailing.lessThanOrEqualTo(view.safeAreaLayoutGuide).offset(-48)
            make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-32)
            make.width.equalTo(288).priority(.high)
            make.height.equalTo(62)
        }
    }

    private func updateTextState() {
        let count = textView.text.count
        placeholderLabel.isHidden = count > 0
        countLabel.text = "\(count)/\(textLimit)"
    }

    @objc private func handleBack() {
        navigationController?.popViewController(animated: true)
    }

    @objc private func selectVideo() {
        var configuration = PHPickerConfiguration(photoLibrary: .shared())
        configuration.filter = .videos
        configuration.selectionLimit = 1
        configuration.preferredAssetRepresentationMode = .current

        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = self
        present(picker, animated: true)
    }

    @objc private func releaseVideo() {
        let content = textView.text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !content.isEmpty else {
            showToast(title: "Release", note: "Please enter content.")
            return
        }

        let theme = themeTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !theme.isEmpty else {
            showToast(title: "Release", note: "Please enter a theme.")
            return
        }

        guard let selectedVideoFileName else {
            showToast(title: "Release", note: "Please select a video.")
            return
        }

        guard let authorID = session.currentMember?.id else {
            showToast(title: "Release", note: "Please log in first.")
            return
        }

        performLoadingOperation(note: "Publishing...") { [weak self] in
            guard let self else { return }
            do {
                let entry = try entryRepository.createVideoEntry(
                    authorID: authorID,
                    content: content,
                    videoFileName: selectedVideoFileName,
                    theme: theme
                )
                NotificationCenter.default.post(name: .trilyEntryCreated, object: entry)
                onEntryCreated()
                navigationController?.popViewController(animated: true)
                showToast(title: "Release", note: "Upload successful.")
            } catch {
                showToast(title: "Release", note: "Failed to save the video. Please try again.")
            }
        }
    }

    @objc private func finishThemeEditing() {
        themeTextField.resignFirstResponder()
    }

    private func updateSelectedVideo(_ url: URL) {
        selectedVideoURL = url
        selectedVideoFileName = url.lastPathComponent
        thumbnailImageView.image = VideoThumbnailGenerator.thumbnail(from: url)
        thumbnailImageView.isHidden = thumbnailImageView.image == nil
        videoIconView.isHidden = thumbnailImageView.image != nil
    }
}

extension ReleaseVideoViewController: UITextViewDelegate {
    func textViewDidChange(_ textView: UITextView) {
        if textView.text.count > textLimit {
            textView.text = String(textView.text.prefix(textLimit))
        }
        updateTextState()
    }
}

extension ReleaseVideoViewController: PHPickerViewControllerDelegate {
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)

        guard let itemProvider = results.first?.itemProvider else { return }
        let videoTypeIdentifier = itemProvider.registeredTypeIdentifiers.first { identifier in
            UTType(identifier)?.conforms(to: .movie) == true
        }

        guard let videoTypeIdentifier else {
            showToast(title: "Upload", note: "Please select a video file.")
            return
        }

        showLoading(note: "Loading...")
        itemProvider.loadFileRepresentation(forTypeIdentifier: videoTypeIdentifier) { [weak self] url, error in
            guard let self else { return }

            if let error {
                Task { @MainActor in
                    self.hideLoading()
                    self.showToast(title: "Upload", note: error.localizedDescription)
                }
                return
            }

            guard let url else {
                Task { @MainActor in
                    self.hideLoading()
                    self.showToast(title: "Upload", note: "Failed to read the video file.")
                }
                return
            }

            do {
                let savedURL = try LocalVideoStore.saveSelectedVideo(from: url)
                Task { @MainActor in
                    self.hideLoading()
                    self.updateSelectedVideo(savedURL)
                }
            } catch {
                Task { @MainActor in
                    self.hideLoading()
                    self.showToast(title: "Upload", note: "Failed to save the video. Please try again.")
                }
            }
        }
    }
}
