import PhotosUI
import SnapKit
import UIKit

@MainActor
final class TrilyProfileOnboardingViewController: UIViewController {
    private let member: MemberRecord
    private weak var memberRepository: MemberRepository?
    private let onBack: () -> Void
    private let onCompleted: (MemberRecord) -> Void

    private let backgroundImageView = UIImageView(image: UIImage(named: "trily_page_background"))
    private let navigationBar = AppNavigationBar()
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let avatarContainerView = UIView()
    private let avatarImageView = UIImageView()
    private let cameraButton = UIButton(type: .custom)
    private let nameLabel = UILabel()
    private let birthdayLabel = UILabel()
    private let locationLabel = UILabel()
    private let genderLabel = UILabel()
    private let nameField = PersonalInfoTextField(placeholder: "Please enter")
    private let birthdayField = PersonalInfoTextField(placeholder: "1999-12-01")
    private let locationField = PersonalInfoTextField(placeholder: "Mali")
    private let maleButton = PersonalInfoGenderButton(gender: .male)
    private let femaleButton = PersonalInfoGenderButton(gender: .female)
    private let saveButton = UIButton(type: .custom)
    private let datePicker = UIDatePicker()
    private let locationPickerView = UIPickerView()
    private let locations = TrilyProfileOnboardingViewController.makeLocationNames()

    private var selectedAvatarImageName: String?
    private var selectedGender: PersonalInfoGender = .male

    init(
        member: MemberRecord,
        memberRepository: MemberRepository?,
        onBack: @escaping () -> Void,
        onCompleted: @escaping (MemberRecord) -> Void
    ) {
        self.member = member
        self.memberRepository = memberRepository
        self.onBack = onBack
        self.onCompleted = onCompleted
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
        setupView()
        configureInitialValues()
    }

    private func setupView() {
        view.backgroundColor = .black
        setupBackground()
        setupNavigation()
        setupSaveButton()
        setupScrollView()
        setupContent()
        setupPickers()
        updateGenderButtons()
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
            style: .darkTransparent,
            onBack: onBack
        )

        view.addSubview(navigationBar)
        navigationBar.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide)
            make.trailing.equalTo(view.safeAreaLayoutGuide)
            make.top.equalTo(view.safeAreaLayoutGuide).offset(12)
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
        saveButton.layer.shadowColor = UIColor(red: 0.91, green: 0.98, blue: 0.36, alpha: 1).cgColor
        saveButton.layer.shadowOpacity = 0.24
        saveButton.layer.shadowOffset = CGSize(width: 0, height: 2)
        saveButton.layer.shadowRadius = 8
        saveButton.addTarget(self, action: #selector(handleSave), for: .touchUpInside)

        view.addSubview(saveButton)
        saveButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.width.equalTo(230)
            make.height.equalTo(62)
            make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-20)
        }
    }

    private func setupScrollView() {
        scrollView.alwaysBounceVertical = true
        scrollView.showsVerticalScrollIndicator = false
        scrollView.keyboardDismissMode = .interactive

        view.addSubview(scrollView)
        scrollView.addSubview(contentView)

        scrollView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
            make.bottom.equalTo(saveButton.snp.top).offset(-28)
        }

        contentView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.width.equalTo(scrollView)
        }
    }

    private func setupContent() {
        setupAvatar()

        nameLabel.text = "Name"
        birthdayLabel.text = "Birthday"
        locationLabel.text = "LOCATION"
        genderLabel.text = "Gender"
        [nameLabel, birthdayLabel, locationLabel, genderLabel].forEach(configureSectionLabel)

        birthdayField.setDropdownVisible(true)
        locationField.setDropdownVisible(true)
        nameField.enableKeyboardDismissal()

        contentView.addSubview(nameLabel)
        contentView.addSubview(nameField)
        contentView.addSubview(birthdayLabel)
        contentView.addSubview(birthdayField)
        contentView.addSubview(locationLabel)
        contentView.addSubview(locationField)
        contentView.addSubview(genderLabel)
        contentView.addSubview(maleButton)
        contentView.addSubview(femaleButton)

        nameLabel.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.top.equalTo(avatarContainerView.snp.bottom).offset(11)
        }

        nameField.snp.makeConstraints { make in
            make.leading.trailing.equalTo(view.safeAreaLayoutGuide).inset(20)
            make.top.equalTo(nameLabel.snp.bottom).offset(7)
            make.height.equalTo(54)
        }

        birthdayLabel.snp.makeConstraints { make in
            make.leading.equalTo(nameLabel)
            make.top.equalTo(nameField.snp.bottom).offset(22)
        }

        birthdayField.snp.makeConstraints { make in
            make.leading.trailing.height.equalTo(nameField)
            make.top.equalTo(birthdayLabel.snp.bottom).offset(9)
        }

        locationLabel.snp.makeConstraints { make in
            make.leading.equalTo(nameLabel)
            make.top.equalTo(birthdayField.snp.bottom).offset(22)
        }

        locationField.snp.makeConstraints { make in
            make.leading.trailing.height.equalTo(nameField)
            make.top.equalTo(locationLabel.snp.bottom).offset(9)
        }

        genderLabel.snp.makeConstraints { make in
            make.leading.equalTo(nameLabel)
            make.top.equalTo(locationField.snp.bottom).offset(22)
        }

        maleButton.snp.makeConstraints { make in
            make.leading.equalTo(nameField)
            make.top.equalTo(genderLabel.snp.bottom).offset(14)
            make.width.equalTo(148)
            make.height.equalTo(66)
            make.bottom.equalToSuperview().offset(-20)
        }

        femaleButton.snp.makeConstraints { make in
            make.trailing.equalTo(nameField)
            make.centerY.width.height.equalTo(maleButton)
        }
    }

    private func setupAvatar() {
        avatarContainerView.isUserInteractionEnabled = true
        avatarContainerView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(selectAvatar)))

        avatarImageView.backgroundColor = UIColor(red: 0.98, green: 0.94, blue: 0.86, alpha: 1)
        avatarImageView.tintColor = UIColor(red: 0.15, green: 0.07, blue: 0.35, alpha: 1)
        avatarImageView.contentMode = .center
        avatarImageView.image = UIImage(named: "group_16")
        avatarImageView.layer.cornerRadius = 40
        avatarImageView.layer.masksToBounds = true

        cameraButton.backgroundColor = .clear
        cameraButton.setImage(UIImage(named: "group_07")?.withRenderingMode(.alwaysOriginal), for: .normal)
        cameraButton.imageView?.contentMode = .scaleAspectFit
        cameraButton.addTarget(self, action: #selector(selectAvatar), for: .touchUpInside)

        contentView.addSubview(avatarContainerView)
        avatarContainerView.addSubview(avatarImageView)
        avatarContainerView.addSubview(cameraButton)

        avatarContainerView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(13)
            make.centerX.equalToSuperview()
            make.width.height.equalTo(80)
        }

        avatarImageView.snp.makeConstraints { make in
            make.top.leading.equalToSuperview()
            make.width.height.equalTo(80)
        }

        cameraButton.snp.makeConstraints { make in
            make.trailing.bottom.equalToSuperview()
            make.width.height.equalTo(28)
        }
    }

    private func setupPickers() {
        datePicker.datePickerMode = .date
        datePicker.preferredDatePickerStyle = .wheels
        datePicker.maximumDate = Date()
        datePicker.date = birthdayDateFormatter.date(from: "1999-12-01") ?? Date()
        birthdayField.inputView = datePicker
        birthdayField.inputAccessoryView = pickerToolbar(action: #selector(confirmBirthday))
        birthdayField.addTarget(self, action: #selector(openBirthdayPicker), for: .touchDown)

        locationPickerView.dataSource = self
        locationPickerView.delegate = self
        locationField.inputView = locationPickerView
        locationField.inputAccessoryView = pickerToolbar(action: #selector(confirmLocation))
        locationField.addTarget(self, action: #selector(openLocationPicker), for: .touchDown)

        maleButton.addTarget(self, action: #selector(selectMale), for: .touchUpInside)
        femaleButton.addTarget(self, action: #selector(selectFemale), for: .touchUpInside)
    }

    private func configureInitialValues() {
        nameField.text = member.displayName == "New Member" ? "" : member.displayName

        let birthday = member.birthday.trimmingCharacters(in: .whitespacesAndNewlines)
        birthdayField.text = birthday.isEmpty ? "1999-12-01" : birthday
        if let date = birthdayDateFormatter.date(from: birthdayField.text ?? "") {
            datePicker.date = date
        }

        let location = member.location.trimmingCharacters(in: .whitespacesAndNewlines)
        let locationName = location.isEmpty ? defaultLocationName : location
        locationField.text = locationName
        selectLocation(named: locationName)

        if let gender = PersonalInfoGender(rawValue: member.gender), !member.gender.isEmpty {
            selectedGender = gender
        }
        updateGenderButtons()

        if let avatarImage = UIImage(named: member.avatarName) ?? LocalImageStore.image(from: member.avatarName) {
            avatarImageView.contentMode = .scaleAspectFill
            avatarImageView.image = avatarImage
        } else {
            avatarImageView.contentMode = .center
            avatarImageView.image = UIImage(named: "group_16")
        }
    }

    private func configureSectionLabel(_ label: UILabel) {
        label.font = .monospacedSystemFont(ofSize: 16, weight: .bold)
        label.textColor = UIColor(red: 0.76, green: 0.61, blue: 1, alpha: 1)
    }

    private func pickerToolbar(action: Selector) -> UIToolbar {
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        toolbar.items = [
            UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil),
            UIBarButtonItem(title: "Done", style: .done, target: self, action: action)
        ]
        return toolbar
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

    @objc private func openBirthdayPicker() {
        birthdayField.becomeFirstResponder()
    }

    @objc private func openLocationPicker() {
        locationField.becomeFirstResponder()
    }

    @objc private func confirmBirthday() {
        birthdayField.text = birthdayDateFormatter.string(from: datePicker.date)
        birthdayField.resignFirstResponder()
    }

    @objc private func confirmLocation() {
        let row = locationPickerView.selectedRow(inComponent: 0)
        if locations.indices.contains(row) {
            locationField.text = locations[row]
        }
        locationField.resignFirstResponder()
    }

    @objc private func selectMale() {
        selectedGender = .male
        updateGenderButtons()
    }

    @objc private func selectFemale() {
        selectedGender = .female
        updateGenderButtons()
    }

    @objc private func handleSave() {
        view.endEditing(true)
        let displayName = (nameField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !displayName.isEmpty else {
            showToast(title: "Unable to save", note: "Name cannot be empty.")
            return
        }
        guard (2...20).contains(displayName.count) else {
            showToast(title: "Unable to save", note: "Name must be 2 to 20 characters.")
            return
        }

        do {
            guard let memberRepository else {
                throw MemberRepository.RepositoryError.memberNotFound
            }
            let avatarName = selectedAvatarImageName ?? member.avatarName
            let updated = try memberRepository.updateProfile(
                memberID: member.id,
                displayName: displayName,
                bio: member.bio,
                avatarName: avatarName,
                birthday: selectedBirthday,
                location: selectedLocation,
                gender: selectedGender.rawValue
            )
            onCompleted(updated)
        } catch {
            showToast(title: "Unable to save", note: "Profile save failed. Please try again later.")
        }
    }

    private func updateGenderButtons() {
        maleButton.isSelected = selectedGender == .male
        femaleButton.isSelected = selectedGender == .female
    }

    private var selectedBirthday: String {
        let birthday = (birthdayField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        return birthday.isEmpty ? "1999-12-01" : birthday
    }

    private var selectedLocation: String {
        let location = (locationField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        return location.isEmpty ? defaultLocationName : location
    }

    private var defaultLocationName: String {
        locations.first { $0 == "Mali" } ?? locations.first ?? "Mali"
    }

    private func selectLocation(named name: String) {
        guard let index = locations.firstIndex(of: name) else { return }
        locationPickerView.selectRow(index, inComponent: 0, animated: false)
    }

    private static func makeLocationNames() -> [String] {
        let locale = Locale(identifier: "en_US")
        var names = Locale.isoRegionCodes.compactMap { locale.localizedString(forRegionCode: $0) }
        names.append("Mali")
        if !names.contains("Kosovo") {
            names.append("Kosovo")
        }
        return Array(Set(names)).sorted {
            $0.localizedCaseInsensitiveCompare($1) == .orderedAscending
        }
    }

    private var birthdayDateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }
}

extension TrilyProfileOnboardingViewController: PHPickerViewControllerDelegate {
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)

        guard let itemProvider = results.first?.itemProvider,
              itemProvider.canLoadObject(ofClass: UIImage.self) else {
            return
        }

        itemProvider.loadObject(ofClass: UIImage.self) { [weak self] object, _ in
            guard let image = object as? UIImage else { return }
            Task { @MainActor [weak self] in
                guard let self else { return }
                avatarImageView.contentMode = .scaleAspectFill
                avatarImageView.image = image
                do {
                    let fileName = try LocalImageStore.saveSelectedImage(image)
                    selectedAvatarImageName = LocalImageStore.entryImagePrefix + fileName
                } catch {
                    showToast(title: "Unable to upload", note: "Please choose another image.")
                }
            }
        }
    }
}

extension TrilyProfileOnboardingViewController: UIPickerViewDataSource, UIPickerViewDelegate {
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        1
    }

    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        locations.count
    }

    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        guard locations.indices.contains(row) else { return nil }
        return locations[row]
    }

    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        guard locations.indices.contains(row) else { return }
        locationField.text = locations[row]
    }
}

private enum PersonalInfoGender: String {
    case male
    case female
}

private final class PersonalInfoTextField: UITextField {
    var rightIconImage: UIImage? {
        didSet {
            configureRightView()
        }
    }

    var isSelectionOnly = false

    override init(frame: CGRect) {
        super.init(frame: frame)
        configure()
    }

    convenience init(placeholder: String) {
        self.init(frame: .zero)
        self.placeholder = placeholder
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func textRect(forBounds bounds: CGRect) -> CGRect {
        bounds.inset(by: textInsets)
    }

    override func editingRect(forBounds bounds: CGRect) -> CGRect {
        textRect(forBounds: bounds)
    }

    override func placeholderRect(forBounds bounds: CGRect) -> CGRect {
        textRect(forBounds: bounds)
    }

    override func caretRect(for position: UITextPosition) -> CGRect {
        isSelectionOnly ? .zero : super.caretRect(for: position)
    }

    override func selectionRects(for range: UITextRange) -> [UITextSelectionRect] {
        isSelectionOnly ? [] : super.selectionRects(for: range)
    }

    override func canPerformAction(_ action: Selector, withSender sender: Any?) -> Bool {
        isSelectionOnly ? false : super.canPerformAction(action, withSender: sender)
    }

    override var placeholder: String? {
        didSet {
            guard let placeholder else {
                attributedPlaceholder = nil
                return
            }
            attributedPlaceholder = NSAttributedString(
                string: placeholder,
                attributes: [
                    .foregroundColor: UIColor(red: 0.47, green: 0.49, blue: 0.50, alpha: 1),
                    .font: UIFont.monospacedSystemFont(ofSize: 16, weight: .regular)
                ]
            )
        }
    }

    func setDropdownVisible(_ isVisible: Bool) {
        rightIconImage = isVisible ? UIImage(named: "trily_dropdown_indicator") : nil
        isSelectionOnly = isVisible
        clearButtonMode = isVisible ? .never : .whileEditing
    }

    private var textInsets: UIEdgeInsets {
        UIEdgeInsets(top: 0, left: 16, bottom: 0, right: rightIconImage == nil ? 16 : 42)
    }

    private func configure() {
        backgroundColor = UIColor(red: 240.0 / 255.0, green: 246.0 / 255.0, blue: 247.0 / 255.0, alpha: 1)
        layer.cornerRadius = 20
        clipsToBounds = true
        borderStyle = .none
        textColor = UIColor(red: 0.47, green: 0.49, blue: 0.50, alpha: 1)
        tintColor = UIColor(red: 0.47, green: 0.49, blue: 0.50, alpha: 1)
        font = .monospacedSystemFont(ofSize: 16, weight: .regular)
        clearButtonMode = .whileEditing
        autocorrectionType = .no
        autocapitalizationType = .words
    }

    private func configureRightView() {
        guard let rightIconImage else {
            rightView = nil
            rightViewMode = .never
            return
        }

        let imageView = UIImageView(image: rightIconImage.withRenderingMode(.alwaysOriginal))
        imageView.contentMode = .scaleAspectFit

        let container = UIView(frame: CGRect(x: 0, y: 0, width: 38, height: 24))
        container.isUserInteractionEnabled = true
        container.addGestureRecognizer(UITapGestureRecognizer(
            target: self,
            action: #selector(handleRightIconTapped)
        ))
        imageView.bounds = CGRect(origin: .zero, size: rightIconImage.size)
        imageView.center = CGPoint(x: container.bounds.midX, y: container.bounds.midY)
        container.addSubview(imageView)
        rightView = container
        rightViewMode = .always
    }

    @objc private func handleRightIconTapped() {
        becomeFirstResponder()
    }
}

private final class PersonalInfoGenderButton: UIButton {
    private let gender: PersonalInfoGender
    private let genderImageView = UIImageView()

    override var isSelected: Bool {
        didSet {
            updateAppearance()
        }
    }

    init(gender: PersonalInfoGender) {
        self.gender = gender
        super.init(frame: .zero)
        setupView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupView() {
        layer.cornerRadius = 18
        layer.borderWidth = 1
        layer.masksToBounds = true

        let imageName = gender == .male ? "man" : "gril"
        genderImageView.image = UIImage(named: imageName)?.withRenderingMode(.alwaysOriginal)
        genderImageView.contentMode = .scaleAspectFit
        genderImageView.isUserInteractionEnabled = false

        addSubview(genderImageView)
        genderImageView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.height.equalTo(48)
        }

        updateAppearance()
    }

    private func updateAppearance() {
        backgroundColor = isSelected
            ? UIColor(red: 231.0 / 255.0, green: 244.0 / 255.0, blue: 128.0 / 255.0, alpha: 1)
            : UIColor(red: 240.0 / 255.0, green: 246.0 / 255.0, blue: 247.0 / 255.0, alpha: 1)
        layer.borderColor = isSelected
            ? UIColor(red: 0.84, green: 0.91, blue: 0.25, alpha: 1).cgColor
            : UIColor.clear.cgColor
    }
}
