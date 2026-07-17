import Foundation

final class AppSession {
    private enum Keys {
        static let currentUserID = "trily.currentUserID"
    }

    private let defaults: UserDefaults

    var currentUser: UserRecord? {
        didSet {
            if let userID = currentUser?.id {
                defaults.set(userID.uuidString, forKey: Keys.currentUserID)
            } else {
                defaults.removeObject(forKey: Keys.currentUserID)
            }
        }
    }

    var persistedUserID: UUID? {
        guard let value = defaults.string(forKey: Keys.currentUserID) else {
            return nil
        }
        return UUID(uuidString: value)
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func clear() {
        currentUser = nil
    }
}
