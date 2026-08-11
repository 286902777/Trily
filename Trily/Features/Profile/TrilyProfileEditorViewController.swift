import PhotosUI
import SnapKit
import UIKit

@MainActor
final class TrilyProfileEditorViewController: UIViewController {
    private let member: MemberRecord
    private let memberRepository: MemberRepository
    private let onSaved: (MemberRecord) -> Void

    private let backgroundImageView = UIImageView(image: UIImage(named: "trily_page_background"))
    private let navigationBar = AppNavigationBar()
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let avatarContainerView = UIView()
    private let avatarImageView = UIImageView()
    private let cameraButton = UIButton(type: .custom)
    private let nameLabel = UILabel()
    private let nameField = UITextField()
    private let bioLabel = UILabel()
    private let bioTextView = UITextView()
    private let bioPlaceholderLabel = UILabel()
    private let saveButton = UIButton(type: .custom)

    private var selectedAvatarName: String?

    init(
        member: MemberRecord,
        memberRepository: MemberRepository,
        onSaved: @escaping (MemberRecord) -> Void
    ) {
        self.member = member
        self.memberRepository = memberRepository
        self.onSaved = onSaved
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override var preferredStatusBarStyle: UIStatusBarStyle {
        .darkContent
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
        configureMember()
    }

    private func setupView() {
        view.backgroundColor = .white
        setupBackground()
        setupNavigation()
        setupSaveButton()
        setupScrollView()
        setupAvatar()
        setupFields()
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
            title: "Edit",
            showsBackButton: true,
            style: .lightTitle,
            onBack: { [weak self] in
                self?.navigationController?.popViewController(animated: true)
            }
        )
        view.addSubview(navigationBar)
        navigationBar.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-20)
            make.top.equalTo(view.safeAreaLayoutGuide)
        }
    }

    private func setupSaveButton() {
        saveButton.setTitle("Save", for: .normal)
        saveButton.setTitleColor(.black, for: .normal)
        saveButton.titleLabel?.font = .monospacedSystemFont(ofSize: 20, weight: .bold)
        saveButton.backgroundColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1)
        saveButton.layer.cornerRadius = 31
        saveButton.layer.borderWidth = 1
        saveButton.layer.borderColor = UIColor.white.withAlphaComponent(0.55).cgColor
        saveButton.addTarget(self, action: #selector(saveProfile), for: .touchUpInside)

        view.addSubview(saveButton)
        saveButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.width.equalTo(230)
            make.height.equalTo(62)
            make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-62)
        }
    }

    private func setupScrollView() {
        scrollView.showsVerticalScrollIndicator = false
        scrollView.alwaysBounceVertical = true
        scrollView.keyboardDismissMode = .interactive
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)

        scrollView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom).offset(18)
            make.bottom.equalTo(saveButton.snp.top).offset(-24)
        }
        contentView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.width.equalTo(scrollView)
        }
    }

    private func setupAvatar() {
        avatarImageView.backgroundColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1)
        avatarImageView.contentMode = .scaleAspectFill
        avatarImageView.clipsToBounds = true
        avatarImageView.layer.cornerRadius = 40
        avatarImageView.layer.borderWidth = 0

        cameraButton.backgroundColor = .white
        cameraButton.layer.cornerRadius = 14
        cameraButton.layer.borderWidth = 1
        cameraButton.layer.borderColor = UIColor(red: 0.90, green: 0.96, blue: 0.35, alpha: 1).cgColor
        cameraButton.setImage(UIImage(systemName: "camera"), for: .normal)
        cameraButton.tintColor = .black
        cameraButton.addTarget(self, action: #selector(selectAvatar), for: .touchUpInside)
        avatarContainerView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(selectAvatar)))

        contentView.addSubview(avatarContainerView)
        avatarContainerView.addSubview(avatarImageView)
        avatarContainerView.addSubview(cameraButton)

        avatarContainerView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(12)
            make.centerX.equalToSuperview()
            make.width.height.equalTo(92)
        }
        avatarImageView.snp.makeConstraints { make in
            make.top.leading.equalToSuperview()
            make.width.height.equalTo(80)
        }
        cameraButton.snp.makeConstraints { make in
            make.trailing.bottom.equalToSuperview().inset(8)
            make.width.height.equalTo(28)
        }
    }

    private func setupFields() {
        configureTitleLabel(nameLabel, text: "Name")
        configureTitleLabel(bioLabel, text: "About me")

        nameField.backgroundColor = UIColor(red: 0.99, green: 1.00, blue: 0.94, alpha: 1)
        nameField.textColor = .black
        nameField.tintColor = .black
        nameField.font = .monospacedSystemFont(ofSize: 16, weight: .regular)
        nameField.attributedPlaceholder = placeholder("Please enter")
        nameField.layer.cornerRadius = 27
        nameField.layer.borderWidth = 1
        nameField.layer.borderColor = UIColor(red: 0.90, green: 0.96, blue: 0.35, alpha: 1).cgColor
        nameField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 20, height: 1))
        nameField.leftViewMode = .always
        nameField.enableKeyboardDismissal()

        bioTextView.backgroundColor = UIColor(red: 0.99, green: 1.00, blue: 0.94, alpha: 1)
        bioTextView.textColor = .black
        bioTextView.tintColor = .black
        bioTextView.font = .monospacedSystemFont(ofSize: 16, weight: .regular)
        bioTextView.textContainerInset = UIEdgeInsets(top: 18, left: 16, bottom: 18, right: 16)
        bioTextView.layer.cornerRadius = 20
        bioTextView.layer.borderWidth = 1
        bioTextView.layer.borderColor = UIColor(red: 0.90, green: 0.96, blue: 0.35, alpha: 1).cgColor
        bioTextView.delegate = self
        bioTextView.addKeyboardDoneButton()

        bioPlaceholderLabel.attributedText = placeholder("Please enter")
        bioPlaceholderLabel.isUserInteractionEnabled = false

        [nameLabel, nameField, bioLabel, bioTextView].forEach(contentView.addSubview)
        bioTextView.addSubview(bioPlaceholderLabel)

        nameLabel.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.top.equalTo(avatarContainerView.snp.bottom).offset(36)
        }
        nameField.snp.makeConstraints { make in
            make.leading.trailing.equalTo(view.safeAreaLayoutGuide).inset(20)
            make.top.equalTo(nameLabel.snp.bottom).offset(7)
            make.height.equalTo(54)
        }
        bioLabel.snp.makeConstraints { make in
            make.leading.equalTo(nameLabel)
            make.top.equalTo(nameField.snp.bottom).offset(35)
        }
        bioTextView.snp.makeConstraints { make in
            make.leading.trailing.equalTo(nameField)
            make.top.equalTo(bioLabel.snp.bottom).offset(8)
            make.height.equalTo(112)
            make.bottom.equalToSuperview().offset(-24)
        }
        bioPlaceholderLabel.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(20)
            make.top.equalToSuperview().offset(18)
        }
    }

    private func configureTitleLabel(_ label: UILabel, text: String) {
        label.text = text
        label.font = .monospacedSystemFont(ofSize: 19, weight: .bold)
        label.textColor = .black
    }

    private func placeholder(_ text: String) -> NSAttributedString {
        NSAttributedString(
            string: text,
            attributes: [
                .foregroundColor: UIColor.black,
                .font: UIFont.monospacedSystemFont(ofSize: 16, weight: .regular)
            ]
        )
    }

    private func configureMember() {
        nameField.text = member.displayName
        bioTextView.text = member.bio
        bioPlaceholderLabel.isHidden = !member.bio.isEmpty
        avatarImageView.image = UIImage(named: member.avatarName)
            ?? LocalImageStore.image(from: member.avatarName)
            ?? UIImage(named: "group_16")
        if avatarImageView.image?.isSymbolImage == true {
            avatarImageView.contentMode = .center
            avatarImageView.tintColor = .white
        }
    }

    @objc private func selectAvatar() {
        var configuration = PHPickerConfiguration(photoLibrary: .shared())
        configuration.filter = .images
        configuration.selectionLimit = 1
        configuration.preferredAssetRepresentationMode = .current
        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = self
        present(picker, animated: true)
    }

    @objc private func saveProfile() {
        view.endEditing(true)
        let name = (nameField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let bio = bioTextView.text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard (2...20).contains(name.count) else {
            showToast(title: "Unable to save", note: "Name must be 2 to 20 characters.")
            return
        }
        guard bio.count <= 150 else {
            showToast(title: "Unable to save", note: "About me cannot exceed 150 characters.")
            return
        }

        saveButton.isEnabled = false
        showLoading(note: "Saving profile...")
        DispatchQueue.main.asyncAfter(deadline: .now() + Double.random(in: 1...2)) { [weak self] in
            guard let self else { return }

            do {
                let updatedMember = try memberRepository.updateProfile(
                    memberID: member.id,
                    displayName: name,
                    bio: bio,
                    avatarName: selectedAvatarName ?? member.avatarName,
                    birthday: member.birthday,
                    location: member.location,
                    gender: member.gender
                )
                hideLoading()
                saveButton.isEnabled = true
                ToastManager.shared.show(
                    note: "Your personal information has been updated.",
                    in: navigationController?.view ?? view
                )
                onSaved(updatedMember)
            } catch {
                hideLoading()
                saveButton.isEnabled = true
                showToast(title: "Unable to save", note: "Profile save failed. Please try again later.")
            }
        }
    }
}

extension TrilyProfileEditorViewController: UITextViewDelegate {
    func textViewDidChange(_ textView: UITextView) {
        bioPlaceholderLabel.isHidden = !textView.text.isEmpty
    }
}

extension TrilyProfileEditorViewController: PHPickerViewControllerDelegate {
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)
        guard let provider = results.first?.itemProvider,
              provider.canLoadObject(ofClass: UIImage.self) else { return }

        provider.loadObject(ofClass: UIImage.self) { [weak self] object, _ in
            guard let image = object as? UIImage else { return }
            Task { @MainActor [weak self] in
                guard let self else { return }
                do {
                    let fileName = try LocalImageStore.saveSelectedImage(image)
                    selectedAvatarName = LocalImageStore.entryImagePrefix + fileName
                    avatarImageView.contentMode = .scaleAspectFill
                    avatarImageView.image = image
                } catch {
                    showToast(title: "Unable to upload", note: "Please choose another image.")
                }
            }
        }
    }
}
