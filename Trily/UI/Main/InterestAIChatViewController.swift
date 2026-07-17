import SnapKit
import UIKit

private struct InterestAIChatMessage {
    let text: String
    let isOutgoing: Bool
    let time: String
}

@MainActor
final class InterestAIChatViewController: UIViewController {
    private let navigationBar = AppNavigationBar()
    private let suggestionCardView = UIView()
    private let suggestionBackgroundImageView = UIImageView(image: UIImage(named: "chat_bg"))
    private let assistantImageView = UIImageView(image: UIImage(named: "pople_bg"))
    private let messagesPanelView = UIView()
    private let inputBarView = UIView()
    private let messageTextField = UITextField()
    private let sendButton = UIButton(type: .custom)
    private lazy var collectionView = UICollectionView(
        frame: .zero,
        collectionViewLayout: Self.makeLayout()
    )
    private let emptyView = TEmptyView()

    private var inputBottomConstraint: Constraint?
    private var pendingReplyCount = 0
    private var messages: [InterestAIChatMessage] = [
        InterestAIChatMessage(
            text: "Hi there! I'm Kico, your AI\nbuddy for all things fun and\ncreative.",
            isOutgoing: false,
            time: "12:00"
        ),
        InterestAIChatMessage(
            text: "Hey Kico! That sounds\nawesome.",
            isOutgoing: true,
            time: "12:00"
        )
    ]

    override var preferredStatusBarStyle: UIStatusBarStyle {
        .lightContent
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
        observeKeyboard()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private func setupView() {
        view.backgroundColor = .black
        setupNavigation()
        setupSuggestionCard()
        setupMessagesPanel()
        setupInputBar()
    }

    private func setupNavigation() {
        navigationBar.configure(
            title: "",
            showsBackButton: true,
            style: .darkTitle,
            onBack: { [weak self] in
                self?.navigationController?.popViewController(animated: true)
            }
        )

        view.addSubview(navigationBar)
        navigationBar.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.top.equalTo(view.safeAreaLayoutGuide).offset(12)
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-20)
        }
    }

    private func setupSuggestionCard() {
        suggestionCardView.clipsToBounds = false

        suggestionBackgroundImageView.contentMode = .scaleAspectFill
        suggestionBackgroundImageView.clipsToBounds = true
        suggestionBackgroundImageView.layer.cornerRadius = 18

        assistantImageView.contentMode = .scaleAspectFit

        let suggestions = [
            makeSuggestionButton(title: "3-day itinerary tips?"),
            makeSuggestionButton(title: "Best travel time?"),
            makeSuggestionButton(title: "How to save money?")
        ]
        let suggestionStackView = UIStackView(arrangedSubviews: suggestions)
        suggestionStackView.axis = .vertical
        suggestionStackView.alignment = .leading
        suggestionStackView.spacing = 10

        view.addSubview(suggestionCardView)
        suggestionCardView.addSubview(suggestionBackgroundImageView)
        suggestionCardView.addSubview(assistantImageView)
        suggestionCardView.addSubview(suggestionStackView)

        suggestionCardView.snp.makeConstraints { make in
            make.leading.equalTo(view.safeAreaLayoutGuide).offset(20)
            make.trailing.equalTo(view.safeAreaLayoutGuide).offset(-20)
            make.top.equalTo(navigationBar.snp.bottom).offset(16)
            make.height.equalTo(136)
        }

        suggestionBackgroundImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        assistantImageView.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(8)
            make.bottom.equalToSuperview()
            make.width.equalTo(129)
            make.height.equalTo(173)
        }

        suggestionStackView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(20)
            make.centerY.equalToSuperview().offset(1)
            make.trailing.lessThanOrEqualTo(assistantImageView.snp.leading).offset(-8)
        }
    }

    private func makeSuggestionButton(title: String) -> UIButton {
        let button = UIButton(type: .custom)
        button.setTitle(title, for: .normal)
        button.setTitleColor(.black, for: .normal)
        button.titleLabel?.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        button.backgroundColor = .white
        button.layer.cornerRadius = 10
        button.contentEdgeInsets = UIEdgeInsets(top: 0, left: 10, bottom: 0, right: 10)
        button.addTarget(self, action: #selector(selectSuggestion(_:)), for: .touchUpInside)
        button.snp.makeConstraints { make in
            make.height.equalTo(30)
        }
        return button
    }

    private func setupMessagesPanel() {
        messagesPanelView.backgroundColor = .white
        messagesPanelView.layer.cornerRadius = 38
        messagesPanelView.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        messagesPanelView.clipsToBounds = true

        collectionView.backgroundColor = .clear
        collectionView.alwaysBounceVertical = true
        collectionView.showsVerticalScrollIndicator = false
        collectionView.keyboardDismissMode = .interactive
        collectionView.contentInsetAdjustmentBehavior = .never
        collectionView.dataSource = self
        collectionView.register(
            InterestAIChatMessageCell.self,
            forCellWithReuseIdentifier: InterestAIChatMessageCell.reuseIdentifier
        )

        view.addSubview(messagesPanelView)
        messagesPanelView.addSubview(collectionView)
        messagesPanelView.addSubview(emptyView)

        messagesPanelView.snp.makeConstraints { make in
            make.leading.trailing.bottom.equalToSuperview()
            make.top.equalTo(suggestionCardView.snp.bottom).offset(21)
        }

        collectionView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.top.equalToSuperview().offset(10)
        }

        emptyView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview()
            make.top.bottom.equalTo(collectionView)
        }
    }

    private func setupInputBar() {
        inputBarView.backgroundColor = UIColor(red: 0.92, green: 0.68, blue: 0.98, alpha: 1)
        inputBarView.layer.cornerRadius = 27
        inputBarView.clipsToBounds = true

        messageTextField.attributedPlaceholder = NSAttributedString(
            string: "Say something",
            attributes: [
                .foregroundColor: UIColor.black.withAlphaComponent(0.52),
                .font: UIFont.monospacedSystemFont(ofSize: 14, weight: .regular)
            ]
        )
        messageTextField.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        messageTextField.textColor = .black
        messageTextField.returnKeyType = .send
        messageTextField.delegate = self

        sendButton.setImage(UIImage(named: "send")?.withRenderingMode(.alwaysOriginal), for: .normal)
        sendButton.imageView?.contentMode = .scaleAspectFit
        sendButton.addTarget(self, action: #selector(sendText), for: .touchUpInside)

        messagesPanelView.addSubview(inputBarView)
        inputBarView.addSubview(messageTextField)
        inputBarView.addSubview(sendButton)

        inputBarView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(20)
            make.height.equalTo(55)
            inputBottomConstraint = make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-28).constraint
        }

        messageTextField.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(17)
            make.trailing.equalTo(sendButton.snp.leading).offset(-12)
            make.centerY.equalToSuperview()
        }

        sendButton.snp.makeConstraints { make in
            make.trailing.equalToSuperview().offset(-17)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(30)
        }

        collectionView.snp.makeConstraints { make in
            make.bottom.equalTo(inputBarView.snp.top).offset(-16)
        }

        updateEmptyState()
    }

    private static func makeLayout() -> UICollectionViewLayout {
        let itemSize = NSCollectionLayoutSize(
            widthDimension: .fractionalWidth(1),
            heightDimension: .estimated(120)
        )
        let item = NSCollectionLayoutItem(layoutSize: itemSize)
        let group = NSCollectionLayoutGroup.vertical(layoutSize: itemSize, subitems: [item])
        let section = NSCollectionLayoutSection(group: group)
        section.interGroupSpacing = 0
        section.contentInsets = NSDirectionalEdgeInsets(top: 0, leading: 0, bottom: 12, trailing: 0)
        return UICollectionViewCompositionalLayout(section: section)
    }

    private func observeKeyboard() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillChangeFrame(_:)),
            name: UIResponder.keyboardWillChangeFrameNotification,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillHide(_:)),
            name: UIResponder.keyboardWillHideNotification,
            object: nil
        )
    }

    @objc private func selectSuggestion(_ sender: UIButton) {
        guard let title = sender.title(for: .normal) else { return }
        handleUserMessage(title)
    }

    @objc private func sendText() {
        let text = messageTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !text.isEmpty else { return }
        messageTextField.text = nil
        handleUserMessage(text)
    }

    private func handleUserMessage(_ text: String) {
        appendMessage(text: text, isOutgoing: true)

        let reply = matchedReply(for: text)
        let replyPosition = pendingReplyCount
        pendingReplyCount += 1
        let delay = UInt64(650_000_000 + replyPosition * 350_000_000)

        Task { [weak self] in
            try? await Task.sleep(nanoseconds: delay)
            guard let self else { return }
            pendingReplyCount = max(0, pendingReplyCount - 1)
            appendMessage(text: reply, isOutgoing: false)
        }
    }

    private func matchedReply(for text: String) -> String {
        let normalizedText = text.folding(
            options: [.caseInsensitive, .diacriticInsensitive],
            locale: .current
        )

        func containsAny(_ keywords: [String]) -> Bool {
            keywords.contains { normalizedText.contains($0) }
        }

        if containsAny(["itinerary", "3-day", "three day", "route"]) {
            return "For a 3-day trip, spend day 1 exploring the city center, day 2 visiting the must-see sights, and day 3 enjoying local food and a relaxed sunset spot. Tell me your destination and I'll make it specific."
        }

        if containsAny(["best time", "when to go", "season", "weather"]) {
            return "Spring and early autumn are usually the sweet spots for mild weather, fewer crowds, and better prices. Share the destination and travel month so I can narrow it down."
        }

        if containsAny(["save money", "budget", "cheap", "cost", "price"]) {
            return "Set a daily budget, book transport early, stay near public transit, eat where locals do, and group nearby attractions together. I can also build a budget breakdown for your destination."
        }

        if containsAny(["hotel", "hostel", "stay", "room"]) {
            return "Choose a place near public transit and the area you'll visit most. Compare the total price, recent reviews, cancellation policy, and late check-in rules before booking."
        }

        if containsAny(["food", "restaurant", "eat", "cafe"]) {
            return "Try local markets at breakfast, a popular neighborhood restaurant for lunch, and one regional specialty for dinner. Tell me the city and any dietary needs for a tailored food list."
        }

        if containsAny(["flight", "train", "bus", "transport", "airport"]) {
            return "Compare total travel time as well as price. Book long-distance tickets early, use local transit passes for busy days, and leave extra time for airport or station transfers."
        }

        if containsAny(["attraction", "activity", "things to do", "visit"]) {
            return "Mix one major attraction with a neighborhood walk and a local experience each day. That keeps the plan interesting without making it feel rushed. Which destination are you exploring?"
        }

        if containsAny(["pack", "luggage", "bring"]) {
            return "Pack for the weather and planned activities: comfortable shoes, a light layer, charger, travel documents, and a small day bag. I can make a destination-specific checklist too."
        }

        if containsAny(["safe", "safety", "emergency"]) {
            return "Keep digital copies of important documents, use trusted transport, watch your belongings in crowded areas, and save local emergency numbers before you go."
        }

        if containsAny(["thank", "thanks"]) {
            return "You're welcome! Send me your destination, dates, and budget whenever you're ready, and we'll shape the next part of your trip."
        }

        let words = Set(normalizedText.components(separatedBy: .letters.inverted).filter { !$0.isEmpty })
        if !words.isDisjoint(with: ["hi", "hello", "hey"]) {
            return "Hi! I'm Kico. Tell me where you want to go, how many days you have, and what kind of trip you enjoy."
        }

        return "I can help with that. Tell me the destination, travel dates, budget, and what matters most to you, and I'll turn it into a practical travel plan."
    }

    private func appendMessage(text: String, isOutgoing: Bool) {
        let indexPath = IndexPath(item: messages.count, section: 0)
        messages.append(InterestAIChatMessage(text: text, isOutgoing: isOutgoing, time: "12:00"))
        updateEmptyState()
        collectionView.performBatchUpdates {
            collectionView.insertItems(at: [indexPath])
        } completion: { [weak self] _ in
            self?.collectionView.scrollToItem(at: indexPath, at: .bottom, animated: true)
        }
    }

    private func updateEmptyState() {
        let isEmpty = messages.isEmpty
        emptyView.isHidden = !isEmpty
        collectionView.isHidden = isEmpty
    }

    @objc private func keyboardWillChangeFrame(_ notification: Notification) {
        guard
            let frame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect,
            let duration = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? TimeInterval
        else { return }

        let overlap = max(0, view.bounds.maxY - frame.minY)
        inputBottomConstraint?.update(offset: overlap > 0 ? -(overlap + 12) : -28)
        UIView.animate(withDuration: duration) {
            self.view.layoutIfNeeded()
        }
    }

    @objc private func keyboardWillHide(_ notification: Notification) {
        let duration = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? TimeInterval ?? 0.25
        inputBottomConstraint?.update(offset: -28)
        UIView.animate(withDuration: duration) {
            self.view.layoutIfNeeded()
        }
    }
}

extension InterestAIChatViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        messages.count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: InterestAIChatMessageCell.reuseIdentifier,
            for: indexPath
        ) as? InterestAIChatMessageCell else {
            return UICollectionViewCell()
        }
        cell.configure(with: messages[indexPath.item])
        return cell
    }
}

extension InterestAIChatViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        sendText()
        textField.resignFirstResponder()
        return true
    }
}

private final class InterestAIChatMessageCell: UICollectionViewCell {
    static let reuseIdentifier = "InterestAIChatMessageCell"

    private let timeLabel = UILabel()
    private let avatarContainerView = UIView()
    private let avatarImageView = UIImageView()
    private let bubbleView = UIView()
    private let messageLabel = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(with message: InterestAIChatMessage) {
        timeLabel.text = message.time
        messageLabel.text = message.text
        bubbleView.backgroundColor = message.isOutgoing
            ? UIColor(red: 0.91, green: 0.66, blue: 0.97, alpha: 1)
            : UIColor(red: 0.88, green: 0.96, blue: 0.43, alpha: 1)
        avatarContainerView.backgroundColor = message.isOutgoing
            ? UIColor(red: 0.74, green: 0.63, blue: 0.98, alpha: 1)
            : UIColor(red: 0.91, green: 0.66, blue: 0.97, alpha: 1)
        avatarImageView.image = UIImage(named: message.isOutgoing ? "home_avatar" : "pople_bg")

        avatarContainerView.snp.remakeConstraints { make in
            make.top.equalTo(timeLabel.snp.bottom).offset(10)
            make.width.height.equalTo(40)
            if message.isOutgoing {
                make.trailing.equalToSuperview().offset(-20)
            } else {
                make.leading.equalToSuperview().offset(20)
            }
        }

        bubbleView.snp.remakeConstraints { make in
            make.top.equalTo(timeLabel.snp.bottom).offset(10)
            make.bottom.equalToSuperview().offset(-14)
            make.width.lessThanOrEqualTo(265)
            if message.isOutgoing {
                make.trailing.equalTo(avatarContainerView.snp.leading).offset(-18)
                make.leading.greaterThanOrEqualToSuperview().offset(20)
            } else {
                make.leading.equalTo(avatarContainerView.snp.trailing).offset(16)
                make.trailing.lessThanOrEqualToSuperview().offset(-20)
            }
        }
    }

    private func setupView() {
        timeLabel.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        timeLabel.textColor = UIColor(white: 0.48, alpha: 1)
        timeLabel.textAlignment = .center

        avatarContainerView.layer.cornerRadius = 20
        avatarContainerView.clipsToBounds = true

        avatarImageView.contentMode = .scaleAspectFill
        avatarImageView.clipsToBounds = true

        bubbleView.layer.cornerRadius = 10
        bubbleView.clipsToBounds = true

        messageLabel.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        messageLabel.textColor = .black
        messageLabel.numberOfLines = 0

        contentView.addSubview(timeLabel)
        contentView.addSubview(avatarContainerView)
        avatarContainerView.addSubview(avatarImageView)
        contentView.addSubview(bubbleView)
        bubbleView.addSubview(messageLabel)

        timeLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(8)
            make.centerX.equalToSuperview()
        }

        avatarImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        messageLabel.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(UIEdgeInsets(top: 10, left: 10, bottom: 10, right: 10))
        }
    }
}
