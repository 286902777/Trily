import UIKit

enum MainTab: CaseIterable, Hashable {
    case home
    case feed
    case messages
    case profile

    var title: String {
        switch self {
        case .home:
            return "首页"
        case .feed:
            return "动态"
        case .messages:
            return "消息"
        case .profile:
            return "我的"
        }
    }

    var symbolName: String {
        switch self {
        case .home:
            return "house"
        case .feed:
            return "bubble.left.and.bubble.right"
        case .messages:
            return "message"
        case .profile:
            return "person"
        }
    }

    var selectedSymbolName: String {
        switch self {
        case .home:
            return "house.fill"
        case .feed:
            return "bubble.left.and.bubble.right.fill"
        case .messages:
            return "message.fill"
        case .profile:
            return "person.fill"
        }
    }
}

final class MainTabBarView: UIView {
    private var buttons: [MainTab: UIButton] = [:]
    private let badgeLabel = UILabel()
    private var selectedTab: MainTab = .home

    var onSelect: ((MainTab) -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
        select(tab: .home)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func select(tab: MainTab) {
        selectedTab = tab
        for (item, button) in buttons {
            var configuration = button.configuration ?? .plain()
            configuration.image = UIImage(systemName: item == tab ? item.selectedSymbolName : item.symbolName)
            configuration.baseForegroundColor = item == tab ? .systemBlue : .secondaryLabel
            button.configuration = configuration
        }
    }

    func setUnreadCount(_ count: Int64) {
        badgeLabel.isHidden = count <= 0
        badgeLabel.text = count > 99 ? "99+" : "\(count)"
    }

    private func setupView() {
        backgroundColor = .systemBackground
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.08
        layer.shadowRadius = 12
        layer.shadowOffset = CGSize(width: 0, height: -4)
        translatesAutoresizingMaskIntoConstraints = false

        let stack = UIStackView()
        stack.axis = .horizontal
        stack.distribution = .fillEqually
        stack.translatesAutoresizingMaskIntoConstraints = false

        for tab in MainTab.allCases {
            let button = makeButton(for: tab)
            buttons[tab] = button
            stack.addArrangedSubview(button)
        }

        badgeLabel.backgroundColor = .systemRed
        badgeLabel.textColor = .white
        badgeLabel.font = .systemFont(ofSize: 10, weight: .bold)
        badgeLabel.textAlignment = .center
        badgeLabel.layer.cornerRadius = 8
        badgeLabel.layer.masksToBounds = true
        badgeLabel.isHidden = true
        badgeLabel.translatesAutoresizingMaskIntoConstraints = false

        addSubview(stack)
        addSubview(badgeLabel)

        NSLayoutConstraint.activate([
            heightAnchor.constraint(equalToConstant: 64),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),
            stack.topAnchor.constraint(equalTo: topAnchor, constant: 6),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -6),

            badgeLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 16),
            badgeLabel.heightAnchor.constraint(equalToConstant: 16),
            badgeLabel.topAnchor.constraint(equalTo: topAnchor, constant: 8),
            badgeLabel.centerXAnchor.constraint(equalTo: centerXAnchor, constant: 48)
        ])
    }

    private func makeButton(for tab: MainTab) -> UIButton {
        var configuration = UIButton.Configuration.plain()
        configuration.title = tab.title
        configuration.image = UIImage(systemName: tab.symbolName)
        configuration.imagePlacement = .top
        configuration.imagePadding = 3
        configuration.baseForegroundColor = .secondaryLabel

        let button = UIButton(configuration: configuration)
        button.tag = MainTab.allCases.firstIndex(of: tab) ?? 0
        button.addTarget(self, action: #selector(handleTap(_:)), for: .touchUpInside)
        return button
    }

    @objc private func handleTap(_ sender: UIButton) {
        let tab = MainTab.allCases[sender.tag]
        select(tab: tab)
        onSelect?(tab)
    }
}
