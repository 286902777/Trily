import PhotosUI
import SnapKit
import UIKit

struct TrilyActivityDraft {
    let description: String
    let destination: String
    let startDate: Date
    let endDate: Date
    let minimumBudget: Int
    let maximumBudget: Int
    let buddiesNeeded: Int
    let image: UIImage
}

@MainActor
final class TrilyActivityEditorViewController: UIViewController {
    private let session: AppSession
    private let balanceStore: CreditBalanceStore
    private let travelActivityRepository: TravelActivityRepository
    private let activity: TravelActivityRecord?
    private let onLogIn: () -> Void
    private let onPublished: (() -> Void)?
    private let backgroundImageView = UIImageView(image: UIImage(named: "trily_page_background"))
    private let navigationBar = AppNavigationBar()
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let descriptionField = UITextField()
    private let destinationField = UITextField()
    private let startDateField = ActivityDateTextField()
    private let endDateField = ActivityDateTextField()
    private let minimumBudgetField = UITextField()
    private let maximumBudgetField = UITextField()
    private let buddiesField = UITextField()
    private let uploadButton = UIButton(type: .custom)
    private let uploadImageView = UIImageView()
    private let uploadIconView = UIImageView(image: UIImage(named: "release_video_camera"))
    private let publishButton = UIButton(type: .custom)
    private let costBadgeView = UIView()
    private let costIconView = UIImageView(image: UIImage(named: "image"))
    private let costLabel = UILabel()
    private let startDatePicker = UIDatePicker()
    private let endDatePicker = UIDatePicker()

    private let accentColor = UIColor(red: 0.90, green: 0.96, blue: 0.35, alpha: 1)
    private let fieldColor = UIColor(red: 0.99, green: 1.00, blue: 0.94, alpha: 1)
    private var selectedImage: UIImage?
    private var didSelectNewImage = false
    private var publishKeyboardManager: KeyboardAvoidanceManager?
    private var scrollKeyboardManager: KeyboardFormScrollManager?

    init(
        session: AppSession,
        balanceStore: CreditBalanceStore? = nil,
        travelActivityRepository: TravelActivityRepository,
        activity: TravelActivityRecord? = nil,
        onLogIn: @escaping () -> Void,
        onPublished: (() -> Void)? = nil
    ) {
        self.session = session
        self.balanceStore = balanceStore ?? CreditBalanceStore()
        self.travelActivityRepository = travelActivityRepository
        self.activity = activity
        self.onLogIn = onLogIn
        self.onPublished = onPublished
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
        setupPickers()
        configureInitialValues()
    }

    private func setupView() {
        view.backgroundColor = .white
        setupBackground()
        setupNavigation()
        setupScrollView()
        setupForm()
        setupPublishButton()
        setupKeyboardHandling()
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

    private func setupScrollView() {
        scrollView.backgroundColor = .clear
        scrollView.showsVerticalScrollIndicator = false
        scrollView.alwaysBounceVertical = true
        scrollView.keyboardDismissMode = .interactive
        scrollView.contentInsetAdjustmentBehavior = .never
        scrollView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 132, right: 0)
        scrollView.verticalScrollIndicatorInsets = scrollView.contentInset

        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        scrollView.snp.makeConstraints { make in
            make.leading.trailing.bottom.equalToSuperview()
            make.top.equalTo(navigationBar.snp.bottom)
        }
        contentView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.width.equalTo(scrollView)
        }
    }

    private func setupForm() {
        let descriptionLabel = makeTitleLabel("Description")
        let destinationLabel = makeTitleLabel("Destination")
        let travelDatesLabel = makeTitleLabel("Travel Dates")
        let budgetLabel = makeTitleLabel("Estimated Budget (PP)")
        let buddiesLabel = makeTitleLabel("Buddies Needed")
        let uploadLabel = makeTitleLabel("Upload (Pic)")
        let budgetSeparator = makeSeparatorLabel()

        configureField(descriptionField, placeholder: "title")
        configureField(destinationField, placeholder: "address")
        configureField(startDateField, placeholder: nil, compact: true)
        configureField(endDateField, placeholder: nil, compact: true)
        configureField(minimumBudgetField, placeholder: "$1", compact: true)
        configureField(maximumBudgetField, placeholder: "$100", compact: true)
        configureField(buddiesField, placeholder: "0 People")

        [minimumBudgetField, maximumBudgetField, buddiesField].forEach {
            $0.keyboardType = .numberPad
            $0.addKeyboardDoneButton()
        }
        minimumBudgetField.addTarget(self, action: #selector(normalizeCurrencyField(_:)), for: .editingChanged)
        maximumBudgetField.addTarget(self, action: #selector(normalizeCurrencyField(_:)), for: .editingChanged)

        startDateField.tintColor = .clear
        endDateField.tintColor = .clear
        startDateField.clearButtonMode = .never
        endDateField.clearButtonMode = .never
        startDateField.delegate = self
        endDateField.delegate = self
        descriptionField.enableKeyboardDismissal()
        destinationField.enableKeyboardDismissal()

        uploadButton.backgroundColor = fieldColor
        uploadButton.layer.cornerRadius = 20
        uploadButton.layer.borderWidth = 1
        uploadButton.layer.borderColor = accentColor.cgColor
        uploadButton.clipsToBounds = true
        uploadButton.addTarget(self, action: #selector(selectImage), for: .touchUpInside)

        uploadImageView.contentMode = .scaleAspectFill
        uploadImageView.clipsToBounds = true
        uploadImageView.isHidden = true
        uploadImageView.isUserInteractionEnabled = false
        uploadIconView.contentMode = .scaleAspectFit
        uploadIconView.isUserInteractionEnabled = false

        [
            descriptionLabel, descriptionField,
            destinationLabel, destinationField,
            travelDatesLabel, startDateField, endDateField,
            budgetLabel, minimumBudgetField, budgetSeparator, maximumBudgetField,
            buddiesLabel, buddiesField,
            uploadLabel, uploadButton
        ].forEach(contentView.addSubview)
        uploadButton.addSubview(uploadImageView)
        uploadButton.addSubview(uploadIconView)

        descriptionLabel.snp.makeConstraints { make in
            make.leading.equalTo(contentView.safeAreaLayoutGuide).offset(20)
            make.top.equalToSuperview().offset(18)
        }
        descriptionField.snp.makeConstraints { make in
            make.leading.trailing.equalTo(contentView.safeAreaLayoutGuide).inset(20)
            make.top.equalTo(descriptionLabel.snp.bottom).offset(22)
            make.height.equalTo(58)
        }
        destinationLabel.snp.makeConstraints { make in
            make.leading.equalTo(descriptionLabel)
            make.top.equalTo(descriptionField.snp.bottom).offset(28)
        }
        destinationField.snp.makeConstraints { make in
            make.leading.trailing.equalTo(descriptionField)
            make.top.equalTo(destinationLabel.snp.bottom).offset(22)
            make.height.equalTo(58)
        }
        travelDatesLabel.snp.makeConstraints { make in
            make.leading.equalTo(descriptionLabel)
            make.top.equalTo(destinationField.snp.bottom).offset(28)
        }
        startDateField.snp.makeConstraints { make in
            make.leading.equalTo(descriptionField)
            make.top.equalTo(travelDatesLabel.snp.bottom).offset(22)
            make.height.equalTo(58)
        }
        endDateField.snp.makeConstraints { make in
            make.leading.equalTo(startDateField.snp.trailing).offset(16)
            make.trailing.equalTo(descriptionField)
            make.centerY.height.equalTo(startDateField)
            make.width.equalTo(startDateField)
        }
        budgetLabel.snp.makeConstraints { make in
            make.leading.equalTo(descriptionLabel)
            make.top.equalTo(startDateField.snp.bottom).offset(28)
        }
        minimumBudgetField.snp.makeConstraints { make in
            make.leading.equalTo(startDateField)
            make.top.equalTo(budgetLabel.snp.bottom).offset(22)
            make.width.equalTo(82)
            make.height.equalTo(58)
        }
        budgetSeparator.snp.makeConstraints { make in
            make.leading.equalTo(minimumBudgetField.snp.trailing).offset(8)
            make.centerY.equalTo(minimumBudgetField)
            make.width.equalTo(24)
        }
        maximumBudgetField.snp.makeConstraints { make in
            make.leading.equalTo(budgetSeparator.snp.trailing).offset(8)
            make.centerY.width.height.equalTo(minimumBudgetField)
        }
        buddiesLabel.snp.makeConstraints { make in
            make.leading.equalTo(descriptionLabel)
            make.top.equalTo(minimumBudgetField.snp.bottom).offset(28)
        }
        buddiesField.snp.makeConstraints { make in
            make.leading.trailing.height.equalTo(descriptionField)
            make.top.equalTo(buddiesLabel.snp.bottom).offset(22)
        }
        uploadLabel.snp.makeConstraints { make in
            make.leading.equalTo(descriptionLabel)
            make.top.equalTo(buddiesField.snp.bottom).offset(28)
        }
        uploadButton.snp.makeConstraints { make in
            make.leading.equalTo(descriptionField)
            make.top.equalTo(uploadLabel.snp.bottom).offset(22)
            make.width.height.equalTo(110)
            make.bottom.equalToSuperview().offset(-28)
        }
        uploadImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        uploadIconView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.width.height.equalTo(24)
        }
    }

    private func setupPublishButton() {
        publishButton.setTitle(activity == nil ? "Publish Post" : "Save Changes", for: .normal)
        publishButton.setTitleColor(.black, for: .normal)
        publishButton.titleLabel?.font = .monospacedSystemFont(ofSize: 20, weight: .bold)
        publishButton.backgroundColor = accentColor
        publishButton.layer.cornerRadius = 31
        publishButton.layer.shadowRadius = 9
        publishButton.addTarget(self, action: #selector(publishPost), for: .touchUpInside)

        costBadgeView.backgroundColor = UIColor(red: 0.68, green: 0.56, blue: 1.0, alpha: 1)
        costBadgeView.layer.cornerRadius = 19
        costBadgeView.layer.borderWidth = 0
        costBadgeView.layer.borderColor = UIColor.clear.cgColor
        costBadgeView.isUserInteractionEnabled = false
        costBadgeView.isHidden = activity != nil
        costIconView.contentMode = .scaleAspectFit
        costLabel.text = "\(TrilyCreditCost.standard)"
        costLabel.font = .monospacedSystemFont(ofSize: 18, weight: .bold)
        costLabel.textColor = .white

        let costStack = UIStackView(arrangedSubviews: [costIconView, costLabel])
        costStack.axis = .horizontal
        costStack.alignment = .center
        costStack.spacing = 5

        view.addSubview(publishButton)
        publishButton.addSubview(costBadgeView)
        costBadgeView.addSubview(costStack)

        var bottomConstraint: Constraint?
        publishButton.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.width.equalTo(292)
            make.height.equalTo(62)
            bottomConstraint = make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-20).constraint
        }
        costBadgeView.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(8)
            make.top.equalToSuperview().offset(-7)
            make.width.equalTo(96)
            make.height.equalTo(38)
        }
        costStack.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        costIconView.snp.makeConstraints { make in
            make.width.height.equalTo(24)
        }

        if let bottomConstraint {
            publishKeyboardManager = KeyboardAvoidanceManager(
                hostView: view,
                bottomConstraint: bottomConstraint,
                restingOffset: -20
            )
        }
    }

    private func setupKeyboardHandling() {
        scrollKeyboardManager = KeyboardFormScrollManager(
            hostView: view,
            scrollView: scrollView,
            restingBottomInset: 132
        )

        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
    }

    private func setupPickers() {
        let today = Calendar.current.startOfDay(for: Date())
        let defaultEndDate = Calendar.current.date(byAdding: .day, value: 3, to: today) ?? today
        let initialStartDate = max(activity?.startDate ?? today, today)
        let initialEndDate = max(activity?.endDate ?? defaultEndDate, initialStartDate)

        configureDatePicker(startDatePicker, date: initialStartDate)
        startDatePicker.minimumDate = today
        startDatePicker.addTarget(self, action: #selector(startDateChanged), for: .valueChanged)
        startDateField.inputView = startDatePicker
        startDateField.inputAccessoryView = pickerToolbar(action: #selector(confirmStartDate))

        configureDatePicker(endDatePicker, date: initialEndDate)
        endDatePicker.minimumDate = initialStartDate
        endDatePicker.addTarget(self, action: #selector(endDateChanged), for: .valueChanged)
        endDateField.inputView = endDatePicker
        endDateField.inputAccessoryView = pickerToolbar(action: #selector(confirmEndDate))
    }

    private func configureInitialValues() {
        if let activity {
            descriptionField.text = activity.title
            destinationField.text = activity.destination
            minimumBudgetField.text = "$\(activity.minimumBudget)"
            maximumBudgetField.text = "$\(activity.maximumBudget)"
            buddiesField.text = "\(activity.capacity) People"
            selectedImage = resolvedImage(named: activity.imageName)
            uploadImageView.image = selectedImage
            uploadImageView.isHidden = selectedImage == nil
            uploadIconView.isHidden = selectedImage != nil
        }
        updateDateFields()
    }

    private func resolvedImage(named imageName: String) -> UIImage? {
        LocalImageStore.image(from: imageName) ?? UIImage(named: imageName)
    }

    private func configureDatePicker(_ picker: UIDatePicker, date: Date) {
        picker.datePickerMode = .date
        picker.preferredDatePickerStyle = .wheels
        picker.locale = Locale(identifier: "en_US")
        picker.date = date
    }

    private func configureField(_ field: UITextField, placeholder: String?, compact: Bool = false) {
        field.backgroundColor = fieldColor
        field.textColor = .black
        field.tintColor = .black
        field.font = .monospacedSystemFont(ofSize: compact ? 14 : 16, weight: .regular)
        field.textAlignment = compact ? .center : .left
        field.layer.cornerRadius = compact ? 20 : 29
        field.layer.borderWidth = 1
        field.layer.borderColor = accentColor.cgColor
        field.autocorrectionType = .no
        field.clearButtonMode = .whileEditing
        field.adjustsFontSizeToFitWidth = compact
        field.minimumFontSize = compact ? 10 : 0

        if let placeholder {
            field.attributedPlaceholder = NSAttributedString(
                string: placeholder,
                attributes: [
                    .foregroundColor: UIColor.black.withAlphaComponent(0.3),
                    .font: UIFont.monospacedSystemFont(ofSize: 16, weight: .regular)
                ]
            )
        }

        if !compact {
            field.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 16, height: 1))
            field.leftViewMode = .always
        }
    }

    private func makeTitleLabel(_ text: String) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = .monospacedSystemFont(ofSize: 20, weight: .bold)
        label.textColor = .black
        return label
    }

    private func makeSeparatorLabel() -> UILabel {
        let label = UILabel()
        label.text = "-"
        label.font = .monospacedSystemFont(ofSize: 22, weight: .bold)
        label.textColor = .black
        label.textAlignment = .center
        return label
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

    private func updateDateFields() {
        startDateField.text = Self.dateFormatter.string(from: startDatePicker.date)
        endDateField.text = Self.dateFormatter.string(from: endDatePicker.date)
    }

    private func currencyValue(from field: UITextField) -> Int? {
        let digits = (field.text ?? "").filter(\.isNumber)
        return Int(digits)
    }

    @objc private func startDateChanged() {
        endDatePicker.minimumDate = startDatePicker.date
        if endDatePicker.date < startDatePicker.date {
            endDatePicker.date = startDatePicker.date
        }
        updateDateFields()
    }

    @objc private func endDateChanged() {
        updateDateFields()
    }

    @objc private func confirmStartDate() {
        startDateChanged()
        startDateField.resignFirstResponder()
    }

    @objc private func confirmEndDate() {
        endDateChanged()
        endDateField.resignFirstResponder()
    }

    @objc private func normalizeCurrencyField(_ field: UITextField) {
        let digits = (field.text ?? "").filter(\.isNumber)
        field.text = "$" + digits
    }

    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }

    @objc private func selectImage() {
        var configuration = PHPickerConfiguration(photoLibrary: .shared())
        configuration.filter = .images
        configuration.selectionLimit = 1
        configuration.preferredAssetRepresentationMode = .current

        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = self
        present(picker, animated: true)
    }

    @objc private func publishPost() {
        view.endEditing(true)

        guard session.currentMember?.isGuest != true else {
            presentLogInPrompt()
            return
        }

        let description = (descriptionField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let destination = (destinationField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let buddiesText = (buddiesField.text ?? "").filter(\.isNumber)

        guard !description.isEmpty else {
            showToast(title: "Publish", note: "Please enter a description.")
            return
        }
        guard !destination.isEmpty else {
            showToast(title: "Publish", note: "Please enter a destination.")
            return
        }

        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let startDate = calendar.startOfDay(for: startDatePicker.date)
        let endDate = calendar.startOfDay(for: endDatePicker.date)
        guard startDate >= today else {
            showToast(title: "Publish", note: "The start date cannot be earlier than today.")
            return
        }
        guard endDate >= startDate else {
            showToast(title: "Publish", note: "The end date cannot be earlier than the start date.")
            return
        }

        guard let minimumBudget = currencyValue(from: minimumBudgetField),
              let maximumBudget = currencyValue(from: maximumBudgetField),
              minimumBudget <= maximumBudget else {
            showToast(title: "Publish", note: "Please enter a valid budget range.")
            return
        }
        guard let buddiesNeeded = Int(buddiesText), buddiesNeeded > 0 else {
            showToast(title: "Publish", note: "Please enter how many buddies are needed.")
            return
        }
        guard let selectedImage else {
            showToast(title: "Publish", note: "Please select an image.")
            return
        }
        guard let memberID = session.currentMember?.id ?? session.persistedMemberID else {
            showToast(title: "Publish", note: "Please log in first.")
            return
        }

        if activity == nil {
            do {
                guard try balanceStore.balance(for: memberID) >= TrilyCreditCost.standard else {
                    presentInsufficientBalance()
                    return
                }
            } catch {
                showToast(title: "Publish", note: "Unable to check your balance right now.")
                return
            }
        }

        let draft = TrilyActivityDraft(
            description: description,
            destination: destination,
            startDate: startDate,
            endDate: endDate,
            minimumBudget: minimumBudget,
            maximumBudget: maximumBudget,
            buddiesNeeded: buddiesNeeded,
            image: selectedImage
        )

        guard activity == nil else {
            startPublishing(draft: draft, memberID: memberID)
            return
        }

        presentSpendConfirmation(draft: draft, memberID: memberID)
    }

    private func presentSpendConfirmation(draft: TrilyActivityDraft, memberID: UUID) {
        publishButton.isEnabled = false
        let controller = TrilySpendConfirmationViewController()
        controller.onCancel = { [weak self] in
            self?.publishButton.isEnabled = true
        }
        controller.onConfirm = { [weak self] in
            self?.startPublishing(draft: draft, memberID: memberID)
        }
        controller.modalPresentationStyle = .overFullScreen
        controller.modalTransitionStyle = .crossDissolve
        present(controller, animated: true)
    }

    private func startPublishing(draft: TrilyActivityDraft, memberID: UUID) {
        publishButton.isEnabled = false
        showLoading(note: activity == nil ? "Publishing..." : "Saving...")
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
            guard let self else { return }

            var didDeductBalance = false
            do {
                if activity == nil {
                    guard try balanceStore.spend(TrilyCreditCost.standard, for: memberID) else {
                        hideLoading()
                        publishButton.isEnabled = true
                        presentInsufficientBalance()
                        return
                    }
                    didDeductBalance = true
                }

                let imageName: String
                if let activity, !didSelectNewImage {
                    imageName = activity.imageName
                } else {
                    let fileName = try LocalImageStore.saveSelectedImage(draft.image)
                    imageName = LocalImageStore.entryImagePrefix + fileName
                }

                if let activity {
                    try travelActivityRepository.updateActivity(
                        id: activity.id,
                        hostMemberID: memberID,
                        title: draft.description,
                        destination: draft.destination,
                        imageName: imageName,
                        startDate: draft.startDate,
                        endDate: draft.endDate,
                        minimumBudget: Int64(draft.minimumBudget),
                        maximumBudget: Int64(draft.maximumBudget),
                        capacity: Int64(draft.buddiesNeeded)
                    )
                } else {
                    try travelActivityRepository.createActivity(
                        hostMemberID: memberID,
                        title: draft.description,
                        destination: draft.destination,
                        imageName: imageName,
                        startDate: draft.startDate,
                        endDate: draft.endDate,
                        minimumBudget: Int64(draft.minimumBudget),
                        maximumBudget: Int64(draft.maximumBudget),
                        capacity: Int64(draft.buddiesNeeded)
                    )
                }
            } catch {
                if didDeductBalance {
                    _ = try? balanceStore.add(TrilyCreditCost.standard, for: memberID)
                }
                hideLoading()
                publishButton.isEnabled = true
                showToast(title: "Publish", note: "Unable to save this activity right now.")
                return
            }

            hideLoading()
            publishButton.isEnabled = true
            onPublished?()
            let note = activity == nil
                ? "Activity published successfully."
                : "Activity updated successfully."
            ToastManager.shared.show(note: note, in: navigationController?.view ?? view)
            navigationController?.popViewController(animated: true)
        }
    }

    private func presentLogInPrompt() {
        let controller = TrilyAuthenticationPromptViewController()
        controller.onLogIn = onLogIn
        controller.modalPresentationStyle = .overFullScreen
        controller.modalTransitionStyle = .crossDissolve
        present(controller, animated: true)
    }

    private func presentInsufficientBalance() {
        let controller = TrilyLowBalanceViewController()
        controller.onRecharge = { [weak self] in
            guard let self else { return }
            let creditsController = TrilyWalletViewController(session: session)
            creditsController.hidesBottomBarWhenPushed = true
            navigationController?.pushViewController(creditsController, animated: true)
        }
        controller.modalPresentationStyle = .overFullScreen
        controller.modalTransitionStyle = .crossDissolve
        present(controller, animated: true)
    }

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "MMM d, yyyy"
        return formatter
    }()
}

extension TrilyActivityEditorViewController: UITextFieldDelegate {
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        guard textField === startDateField || textField === endDateField else { return true }

        let today = Calendar.current.startOfDay(for: Date())
        startDatePicker.minimumDate = today
        if startDatePicker.date < today {
            startDatePicker.date = today
        }

        endDatePicker.minimumDate = startDatePicker.date
        if endDatePicker.date < startDatePicker.date {
            endDatePicker.date = startDatePicker.date
        }
        updateDateFields()
        return true
    }

    func textField(
        _ textField: UITextField,
        shouldChangeCharactersIn range: NSRange,
        replacementString string: String
    ) -> Bool {
        textField !== startDateField && textField !== endDateField
    }
}

extension TrilyActivityEditorViewController: PHPickerViewControllerDelegate {
    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)

        guard let provider = results.first?.itemProvider,
              provider.canLoadObject(ofClass: UIImage.self) else { return }

        provider.loadObject(ofClass: UIImage.self) { [weak self] object, _ in
            guard let image = object as? UIImage else { return }
            Task { @MainActor [weak self] in
                guard let self else { return }
                selectedImage = image
                didSelectNewImage = true
                uploadImageView.image = image
                uploadImageView.isHidden = false
                uploadIconView.isHidden = true
            }
        }
    }
}

private extension UITextField {
    func addKeyboardDoneButton() {
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        toolbar.items = [
            UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil),
            UIBarButtonItem(title: "Done", style: .done, target: self, action: #selector(resignFirstResponder))
        ]
        inputAccessoryView = toolbar
    }
}

private final class ActivityDateTextField: UITextField {
    override func caretRect(for position: UITextPosition) -> CGRect {
        .zero
    }

    override func selectionRects(for range: UITextRange) -> [UITextSelectionRect] {
        []
    }

    override func canPerformAction(_ action: Selector, withSender sender: Any?) -> Bool {
        false
    }
}

@MainActor
private final class KeyboardFormScrollManager: NSObject {
    private weak var hostView: UIView?
    private weak var scrollView: UIScrollView?
    private let restingBottomInset: CGFloat

    init(hostView: UIView, scrollView: UIScrollView, restingBottomInset: CGFloat) {
        self.hostView = hostView
        self.scrollView = scrollView
        self.restingBottomInset = restingBottomInset
        super.init()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillChangeFrame(_:)),
            name: UIResponder.keyboardWillChangeFrameNotification,
            object: nil
        )
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    @objc private func keyboardWillChangeFrame(_ notification: Notification) {
        guard let hostView,
              let scrollView,
              hostView.window != nil,
              let keyboardScreenFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else {
            return
        }

        let keyboardFrame = hostView.convert(keyboardScreenFrame, from: nil)
        let overlap = max(0, hostView.bounds.maxY - keyboardFrame.minY)
        let keyboardIsVisible = overlap > 0 && keyboardFrame.intersects(hostView.bounds)
        let bottomInset = restingBottomInset + (keyboardIsVisible ? overlap : 0)
        let duration = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? TimeInterval ?? 0.25
        let curveValue = notification.userInfo?[UIResponder.keyboardAnimationCurveUserInfoKey] as? UInt
            ?? UInt(UIView.AnimationCurve.easeInOut.rawValue)
        let options = UIView.AnimationOptions(rawValue: curveValue << 16)
            .union([.beginFromCurrentState, .allowUserInteraction])

        UIView.animate(withDuration: duration, delay: 0, options: options) {
            scrollView.contentInset.bottom = bottomInset
            scrollView.verticalScrollIndicatorInsets.bottom = bottomInset
            hostView.layoutIfNeeded()
        } completion: { _ in
            guard keyboardIsVisible,
                  let responder = hostView.findFirstResponder() else { return }
            let responderFrame = responder.convert(responder.bounds, to: scrollView)
            scrollView.scrollRectToVisible(responderFrame.insetBy(dx: 0, dy: -24), animated: true)
        }
    }
}

private extension UIView {
    func findFirstResponder() -> UIView? {
        if isFirstResponder { return self }
        for subview in subviews {
            if let responder = subview.findFirstResponder() {
                return responder
            }
        }
        return nil
    }
}
