import Foundation
import Security

enum TrilyCreditCost {
    static let standard = 300
}

struct CreditBalanceStore {
    private let service = "com.kobeOwns.Trily.creditBalance"
    private let initialBalance = 0

    func balance(for memberID: UUID) throws -> Int {
        var query = baseQuery(for: memberID)
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne

        var result: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        if status == errSecItemNotFound {
            return initialBalance
        }
        guard status == errSecSuccess,
              let data = result as? Data,
              let value = String(data: data, encoding: .utf8).flatMap(Int.init) else {
            throw CreditBalanceStoreError.keychain(status)
        }
        return value
    }

    @discardableResult
    func add(_ amount: Int, for memberID: UUID) throws -> Int {
        let updatedBalance = try balance(for: memberID) + amount
        try save(updatedBalance, for: memberID)
        return updatedBalance
    }

    @discardableResult
    func spend(_ amount: Int, for memberID: UUID) throws -> Bool {
        guard amount > 0 else { return true }
        let currentBalance = try balance(for: memberID)
        guard currentBalance >= amount else { return false }
        try save(currentBalance - amount, for: memberID)
        return true
    }

    private func save(_ balance: Int, for memberID: UUID) throws {
        let data = Data(String(balance).utf8)
        let query = baseQuery(for: memberID)
        let attributes: [String: Any] = [kSecValueData as String: data]
        let updateStatus = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)

        if updateStatus == errSecItemNotFound {
            var newItem = query
            newItem[kSecValueData as String] = data
            newItem[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
            let addStatus = SecItemAdd(newItem as CFDictionary, nil)
            guard addStatus == errSecSuccess else {
                throw CreditBalanceStoreError.keychain(addStatus)
            }
            return
        }

        guard updateStatus == errSecSuccess else {
            throw CreditBalanceStoreError.keychain(updateStatus)
        }
    }

    private func baseQuery(for memberID: UUID) -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: memberID.uuidString
        ]
    }
}

private enum CreditBalanceStoreError: LocalizedError {
    case keychain(OSStatus)

    var errorDescription: String? {
        switch self {
        case let .keychain(status):
            return "Unable to update the credit balance (\(status))."
        }
    }
}
