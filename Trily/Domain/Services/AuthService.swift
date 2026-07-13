import CoreData
import Foundation

final class AuthService {
    private let userRepository: UserRepository

    init(userRepository: UserRepository) {
        self.userRepository = userRepository
    }

    func register(account: String, password: String) throws -> UserRecord {
        let normalizedAccount = normalize(account)
        guard !normalizedAccount.isEmpty, !password.isEmpty else {
            throw AuthError.invalidInput
        }
        if try userRepository.user(account: normalizedAccount) != nil {
            throw AuthError.accountAlreadyExists
        }
        return try userRepository.createUser(
            account: normalizedAccount,
            passwordHash: hash(password),
            displayName: "New User",
            isGuest: false
        )
    }

    func login(account: String, password: String) throws -> UserRecord {
        let normalizedAccount = normalize(account)
        guard let object = try userRepository.user(account: normalizedAccount) else {
            throw AuthError.accountNotFound
        }
        guard object.value(forKey: "passwordHash") as? String == hash(password) else {
            throw AuthError.wrongPassword
        }
        return userRepository.record(from: object)
    }

    func continueAsGuest() throws -> UserRecord {
        try userRepository.createUser(
            account: "guest-\(UUID().uuidString)",
            passwordHash: "",
            displayName: "Guest",
            isGuest: true
        )
    }

    private func normalize(_ account: String) -> String {
        account.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    private func hash(_ password: String) -> String {
        String(password.reversed()) + "#trily"
    }

    enum AuthError: Error, Equatable {
        case invalidInput
        case accountAlreadyExists
        case accountNotFound
        case wrongPassword
    }
}
