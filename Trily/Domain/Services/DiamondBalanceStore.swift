import Foundation
import Security

struct DiamondBalanceStore {
    private let service = "com.kobeOwns.Trily.diamondBalance"
    private let initialBalance = 100

    func balance(for userID: UUID) throws -> Int {
        var query = baseQuery(for: userID)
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
            throw DiamondBalanceStoreError.keychain(status)
        }
        return value
    }

    @discardableResult
    func add(_ amount: Int, for userID: UUID) throws -> Int {
        let updatedBalance = try balance(for: userID) + amount
        try save(updatedBalance, for: userID)
        return updatedBalance
    }

    private func save(_ balance: Int, for userID: UUID) throws {
        let data = Data(String(balance).utf8)
        let query = baseQuery(for: userID)
        let attributes: [String: Any] = [kSecValueData as String: data]
        let updateStatus = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)

        if updateStatus == errSecItemNotFound {
            var newItem = query
            newItem[kSecValueData as String] = data
            newItem[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
            let addStatus = SecItemAdd(newItem as CFDictionary, nil)
            guard addStatus == errSecSuccess else {
                throw DiamondBalanceStoreError.keychain(addStatus)
            }
            return
        }

        guard updateStatus == errSecSuccess else {
            throw DiamondBalanceStoreError.keychain(updateStatus)
        }
    }

    private func baseQuery(for userID: UUID) -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: userID.uuidString
        ]
    }
}

private enum DiamondBalanceStoreError: LocalizedError {
    case keychain(OSStatus)

    var errorDescription: String? {
        switch self {
        case let .keychain(status):
            return "Unable to update the diamond balance (\(status))."
        }
    }
}
