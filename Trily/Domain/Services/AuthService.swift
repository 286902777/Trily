import CoreData
import Foundation

final class AuthService {
    private let memberRepository: MemberRepository

    init(memberRepository: MemberRepository) {
        self.memberRepository = memberRepository
    }

    func register(email: String, password: String) throws -> MemberRecord {
        let normalizedEmail = normalizeEmail(email)
        guard isValidEmail(normalizedEmail) else {
            throw AuthError.invalidEmail
        }
        guard password.count >= 6 else {
            throw AuthError.passwordTooShort
        }
        if try memberRepository.member(email: normalizedEmail) != nil {
            throw AuthError.accountAlreadyExists
        }
        return try memberRepository.createMember(
            account: normalizedEmail,
            passwordHash: hash(password),
            displayName: "New Member",
            isGuest: false
        )
    }

    func login(email: String, password: String) throws -> MemberRecord {
        let normalizedEmail = normalizeEmail(email)
        guard !password.isEmpty else {
            throw AuthError.invalidInput
        }
        guard isValidEmail(normalizedEmail) else {
            throw AuthError.invalidEmail
        }
        guard let object = try memberRepository.member(email: normalizedEmail) else {
            throw AuthError.accountNotFound
        }
        guard object.value(forKey: "passwordHash") as? String == hash(password) else {
            throw AuthError.wrongPassword
        }
        return memberRepository.record(from: object)
    }

    func resetPassword(email: String, newPassword: String) throws {
        let normalizedEmail = normalizeEmail(email)
        guard isValidEmail(normalizedEmail) else {
            throw AuthError.invalidEmail
        }
        guard newPassword.count >= 6 else {
            throw AuthError.passwordTooShort
        }
        guard try memberRepository.member(email: normalizedEmail) != nil else {
            throw AuthError.accountNotFound
        }
        try memberRepository.updatePassword(email: normalizedEmail, passwordHash: hash(newPassword))
    }

    func continueAsGuest() throws -> MemberRecord {
        try memberRepository.createMember(
            account: "guest-\(UUID().uuidString)",
            passwordHash: "",
            displayName: "Guest",
            isGuest: true
        )
    }

    private func normalizeEmail(_ email: String) -> String {
        email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    private func isValidEmail(_ email: String) -> Bool {
        guard !email.contains(where: { $0.isWhitespace }) else { return false }
        let parts = email.split(separator: "@", omittingEmptySubsequences: false)
        guard parts.count == 2, !parts[0].isEmpty else { return false }
        let domain = parts[1]
        return domain.contains(".") && !domain.hasPrefix(".") && !domain.hasSuffix(".")
    }

    private func hash(_ password: String) -> String {
        String(password.reversed()) + "#trily"
    }

    enum AuthError: Error, Equatable {
        case invalidInput
        case invalidEmail
        case accountAlreadyExists
        case accountNotFound
        case wrongPassword
        case passwordTooShort
    }
}
