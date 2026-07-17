import Foundation

final class AppSession {
    private enum Keys {
        static let currentMemberID = "trily.currentMemberID"
    }

    private let defaults: UserDefaults

    var currentMember: MemberRecord? {
        didSet {
            if let memberID = currentMember?.id {
                defaults.set(memberID.uuidString, forKey: Keys.currentMemberID)
            } else {
                defaults.removeObject(forKey: Keys.currentMemberID)
            }
        }
    }

    var persistedMemberID: UUID? {
        guard let value = defaults.string(forKey: Keys.currentMemberID) else {
            return nil
        }
        return UUID(uuidString: value)
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func clear() {
        currentMember = nil
    }
}
