import PhotosUI
import SnapKit
import UniformTypeIdentifiers
import UIKit

@MainActor
final class ReleaseVideoViewController: UIViewController {
    private let session: AppSession
    private let postRepository: PostRepository
    private let onPostCreated: () -> Void
    private let backgroundImageView = UIImageView(image: UIImage(named: "c_bg"))
    private let navigationBar = AppNavigationBar()
    private let textContainerView = UIView()
    private let textView = UITextView()
    private let placeholderLabel = UILabel()
    private let countLabel = UILabel()
    private let uploadTitleLabel = UILabel()
    private let videoButton = UIButton(type: .custom)
    private let videoIconView = UIImageView(image: UIImage(systemName: "camera"))
    private let thumbnailImageView = UIImageView()
    private let releaseButton = UIButton(type: .custom)

    private var selectedVideoURL: URL?
    private var selectedVideoFileName: String?
    private let textLimit = 150

    init(
        session: AppSession,
        postRepository: PostRepository,
        onPostCreated: @escaping () -> Void
    ) {
        self.session = session
        self.postRepository = postRepository
        self.onPostCreated = onPostCreated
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
        setupTextBox()
        setupUpload()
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
        textView.font = .monospacedSystemFont(ofSize: 18, weight: .regular)
        textView.textColor = .white
        textView.tintColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1)
        textView.textContainerInset = UIEdgeInsets(top: 28, left: 24, bottom: 38, right: 24)
        textView.textContainer.lineFragmentPadding = 0

        placeholderLabel.text = "Please enter"
        placeholderLabel.font = .monospacedSystemFont(ofSize: 18, weight: .regular)
        placeholderLabel.textColor = .white

        countLabel.font = .monospacedSystemFont(ofSize: 18, weight: .regular)
        countLabel.textColor = .white
        countLabel.textAlignment = .right

        view.addSubview(textContainerView)
        textContainerView.addSubview(textView)
        textContainerView.addSubview(placeholderLabel)
        textContainerView.addSubview(countLabel)

        textContainerView.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-20)
            make.top.equalTo(navigationBar.snp.bottom).offset(50)
            make.height.equalTo(220)
        }

        textView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        placeholderLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(32)
            make.top.equalToSuperview().offset(29)
        }

        countLabel.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-22)
            make.bottom.equalToSuperview().offset(-26)
        }
    }

    private func setupUpload() {
        uploadTitleLabel.text = "Upload (video)"
        uploadTitleLabel.font = .monospacedSystemFont(ofSize: 28, weight: .bold)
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

        view.addSubview(uploadTitleLabel)
        view.addSubview(videoButton)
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

    private func setupReleaseButton() {
        releaseButton.setTitle("Release", for: .normal)
        releaseButton.setTitleColor(.black, for: .normal)
        releaseButton.titleLabel?.font = .monospacedSystemFont(ofSize: 28, weight: .bold)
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
            make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-98)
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
            showToast(title: "Release", message: "Please enter content.")
            return
        }

        guard let selectedVideoFileName else {
            showToast(title: "Release", message: "Please select a video.")
            return
        }

        guard let authorID = session.currentUser?.id else {
            showToast(title: "Release", message: "Please log in first.")
            return
        }

        do {
            _ = try postRepository.createPost(
                authorID: authorID,
                content: content,
                videoFileName: selectedVideoFileName
            )
            onPostCreated()
            navigationController?.popViewController(animated: true)
            showToast(title: "Release", message: "Upload successful.")
        } catch {
            showToast(title: "Release", message: "Failed to save the video. Please try again.")
        }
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
            showToast(title: "Upload", message: "Please select a video file.")
            return
        }

        showLoading(message: "Loading...")
        itemProvider.loadFileRepresentation(forTypeIdentifier: videoTypeIdentifier) { [weak self] url, error in
            guard let self else { return }

            if let error {
                Task { @MainActor in
                    self.hideLoading()
                    self.showToast(title: "Upload", message: error.localizedDescription)
                }
                return
            }

            guard let url else {
                Task { @MainActor in
                    self.hideLoading()
                    self.showToast(title: "Upload", message: "Failed to read the video file.")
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
                    self.showToast(title: "Upload", message: "Failed to save the video. Please try again.")
                }
            }
        }
    }
}
