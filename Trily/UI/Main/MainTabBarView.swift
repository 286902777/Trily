import SnapKit
import UIKit

enum MainTab: CaseIterable, Hashable {
    case home
    case feed
    case messages
    case profile

    var title: String {
        switch self {
        case .home:
            return "Home"
        case .feed:
            return "Feed"
        case .messages:
            return "Messages"
        case .profile:
            return "Profile"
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

    var imageName: String {
        switch self {
        case .home:
            return "group_12"
        case .feed:
            return "group_19"
        case .messages:
            return "group_20"
        case .profile:
            return "group_21"
        }
    }

    var selectedImageName: String {
        switch self {
        case .home:
            return "group_18"
        case .feed:
            return "group_11"
        case .messages:
            return "group_13"
        case .profile:
            return "group_08"
        }
    }
}

final class MainTabBarView: UIView {
    private var buttons: [MainTab: UIButton] = [:]
    private let backgroundImageView = UIImageView()
    private let stackView = UIStackView()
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
            let imageName = item == tab ? item.selectedImageName : item.imageName
            button.setImage(UIImage(named: imageName), for: .normal)
        }
    }

    func setUnreadCount(_ count: Int64) {
        badgeLabel.isHidden = count <= 0
        badgeLabel.text = count > 99 ? "99+" : "\(count)"
    }

    private func setupView() {
        backgroundColor = .clear

        backgroundImageView.image = UIImage(named: "rectangle_04")?.withRenderingMode(.alwaysTemplate)
        backgroundImageView.tintColor = UIColor(red: 0.60, green: 0.62, blue: 0.56, alpha: 0.82)
        backgroundImageView.contentMode = .scaleToFill
        backgroundImageView.isUserInteractionEnabled = false

        stackView.axis = .horizontal
        stackView.alignment = .center
        stackView.distribution = .equalSpacing

        for tab in MainTab.allCases {
            let button = makeButton(for: tab)
            buttons[tab] = button
            stackView.addArrangedSubview(button)
        }

        badgeLabel.backgroundColor = .systemRed
        badgeLabel.textColor = .white
        badgeLabel.font = .systemFont(ofSize: 10, weight: .bold)
        badgeLabel.textAlignment = .center
        badgeLabel.layer.cornerRadius = 8
        badgeLabel.layer.masksToBounds = true
        badgeLabel.isHidden = true

        addSubview(backgroundImageView)
        addSubview(stackView)
        addSubview(badgeLabel)

        snp.makeConstraints { make in
            make.height.equalTo(92)
        }

        backgroundImageView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.bottom.equalToSuperview()
            make.width.equalTo(335)
            make.height.equalTo(72)
            make.leading.greaterThanOrEqualToSuperview().offset(20)
            make.trailing.lessThanOrEqualToSuperview().offset(-20)
        }

        stackView.snp.makeConstraints { make in
            make.leading.trailing.equalTo(backgroundImageView).inset(1)
            make.centerY.equalTo(backgroundImageView)
            make.height.equalTo(68)
        }

        for button in buttons.values {
            button.snp.makeConstraints { make in
                make.width.height.equalTo(68)
            }
        }

        badgeLabel.snp.makeConstraints { make in
            make.width.greaterThanOrEqualTo(16)
            make.height.equalTo(16)
            make.top.equalTo(stackView).offset(8)
            make.centerX.equalTo(buttons[.messages] ?? stackView).offset(18)
        }
    }

    private func makeButton(for tab: MainTab) -> UIButton {
        let button = UIButton(type: .custom)
        button.setImage(UIImage(named: tab.imageName), for: .normal)
        button.imageView?.contentMode = .scaleAspectFit
        button.adjustsImageWhenHighlighted = false
        button.accessibilityLabel = tab.title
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
