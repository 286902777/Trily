import SnapKit
import UIKit

enum MainTab: CaseIterable, Hashable {
    case home
    case feed
    case notes
    case profile

    var title: String {
        switch self {
        case .home:
            return "Home"
        case .feed:
            return "Feed"
        case .notes:
            return "Notes"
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
        case .notes:
            return "note"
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
        case .notes:
            return "note.fill"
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
        case .notes:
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
        case .notes:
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

        addSubview(backgroundImageView)
        addSubview(stackView)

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
