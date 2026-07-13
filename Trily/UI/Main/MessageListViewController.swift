import UIKit

@MainActor
final class MessageListViewController: UIViewController {
    private let messageRepository: MessageRepository

    init(messageRepository: MessageRepository) {
        self.messageRepository = messageRepository
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
    }

    private func setupView() {
        view.backgroundColor = .systemBackground

        let navigationBar = AppNavigationBar()
        navigationBar.configure(title: "Messages")

        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 10
        stack.translatesAutoresizingMaskIntoConstraints = false

        let threads = (try? messageRepository.fetchThreads()) ?? []
        if threads.isEmpty {
            stack.addArrangedSubview(FormControls.bodyLabel("No messages yet."))
        } else {
            threads.forEach { stack.addArrangedSubview(makeThreadView($0)) }
        }

        view.addSubview(navigationBar)
        view.addSubview(stack)

        NSLayoutConstraint.activate([
            navigationBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            navigationBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            navigationBar.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),

            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            stack.topAnchor.constraint(equalTo: navigationBar.bottomAnchor, constant: 16)
        ])
    }

    private func makeThreadView(_ thread: MessageThreadRecord) -> UIView {
        let titleLabel = UILabel()
        titleLabel.text = "System Message"
        titleLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        titleLabel.textColor = .label

        let messageLabel = UILabel()
        messageLabel.text = thread.lastMessageText
        messageLabel.font = .systemFont(ofSize: 14)
        messageLabel.textColor = .secondaryLabel
        messageLabel.numberOfLines = 2

        let unreadLabel = UILabel()
        unreadLabel.text = thread.unreadCount > 0 ? "\(thread.unreadCount)" : ""
        unreadLabel.font = .systemFont(ofSize: 12, weight: .bold)
        unreadLabel.textColor = .white
        unreadLabel.textAlignment = .center
        unreadLabel.backgroundColor = .systemRed
        unreadLabel.layer.cornerRadius = 10
        unreadLabel.layer.masksToBounds = true
        unreadLabel.isHidden = thread.unreadCount <= 0
        unreadLabel.translatesAutoresizingMaskIntoConstraints = false

        let textStack = UIStackView(arrangedSubviews: [titleLabel, messageLabel])
        textStack.axis = .vertical
        textStack.spacing = 6

        let row = UIStackView(arrangedSubviews: [textStack, unreadLabel])
        row.axis = .horizontal
        row.alignment = .center
        row.spacing = 12
        row.backgroundColor = .secondarySystemBackground
        row.layer.cornerRadius = 8
        row.isLayoutMarginsRelativeArrangement = true
        row.directionalLayoutMargins = NSDirectionalEdgeInsets(top: 14, leading: 14, bottom: 14, trailing: 14)

        NSLayoutConstraint.activate([
            unreadLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 20),
            unreadLabel.heightAnchor.constraint(equalToConstant: 20)
        ])

        return row
    }
}
