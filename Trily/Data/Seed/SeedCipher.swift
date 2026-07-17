import CommonCrypto
import Foundation
import UIKit

final class SeedCipher {
    enum CipherError: Error {
        case invalidInput
        case cryptFailed(CCCryptorStatus)
        case textEncodingFailed
    }

    private static let secretBytes = Array("zt0i8g9hjapw1uke".utf8)
    private static let vectorBytes = Array("zelkpqg8wgo3agxp".utf8)

    private init() {}

    static func seal(text: String) throws -> String {
        guard let plainBytes = text.data(using: .utf8) else {
            throw CipherError.textEncodingFailed
        }
        let cipherBytes = try transform(plainBytes, operation: CCOperation(kCCEncrypt))
        return makeHex(from: cipherBytes)
    }

    static func open(hexText: String) throws -> String {
        guard let encryptedBytes = makeData(fromHex: hexText), !encryptedBytes.isEmpty else {
            throw CipherError.invalidInput
        }
        let clearBytes = try transform(encryptedBytes, operation: CCOperation(kCCDecrypt))
        guard let result = String(data: clearBytes, encoding: .utf8) else {
            throw CipherError.textEncodingFailed
        }
        return result
    }

    private static func transform(_ input: Data, operation: CCOperation) throws -> Data {
        var output = [UInt8](repeating: 0, count: input.count + kCCBlockSizeAES128)
        var writtenByteCount = 0

        let status = secretBytes.withUnsafeBytes { secretBuffer in
            vectorBytes.withUnsafeBytes { vectorBuffer in
                input.withUnsafeBytes { inputBuffer in
                    CCCrypt(
                        operation,
                        CCAlgorithm(kCCAlgorithmAES),
                        CCOptions(kCCOptionPKCS7Padding),
                        secretBuffer.baseAddress,
                        secretBytes.count,
                        vectorBuffer.baseAddress,
                        inputBuffer.baseAddress,
                        input.count,
                        &output,
                        output.count,
                        &writtenByteCount
                    )
                }
            }
        }

        guard status == kCCSuccess else {
            throw CipherError.cryptFailed(status)
        }
        return Data(output.prefix(writtenByteCount))
    }

    private static func makeHex(from data: Data) -> String {
        data.map { String(format: "%02x", $0) }.joined()
    }

    private static func makeData(fromHex text: String) -> Data? {
        let normalized = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalized.isEmpty, normalized.count.isMultiple(of: 2) else { return nil }

        var bytes = [UInt8]()
        bytes.reserveCapacity(normalized.count / 2)
        var cursor = normalized.startIndex

        while cursor < normalized.endIndex {
            let next = normalized.index(cursor, offsetBy: 2)
            guard let byte = UInt8(normalized[cursor..<next], radix: 16) else { return nil }
            bytes.append(byte)
            cursor = next
        }
        return Data(bytes)
    }
}

struct SeedRouteEnvelope: Decodable {
    let code: String
    let message: String?
    let result: String?
}

struct SeedRouteConfiguration: Equatable {
    let hostURL: URL?
    let requiresLogin: Bool
}

enum SeedRouteError: LocalizedError {
    case invalidResponse
    case invalidPayload
    case serverMessage(String)
    case network(SeedNetworkError)
    case cipher(Error)

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "The route service returned an invalid response."
        case .invalidPayload:
            return "The route configuration is invalid."
        case .serverMessage(let message):
            return message
        case .network(let error):
            return error.localizedDescription
        case .cipher:
            return "Failed to read the encrypted route response."
        }
    }
}

private enum SeedRouteDefaultsKey {
    static let isOpen = "trily.isOpenH"
    static let pushToken = "trily.pushToken"
    static let hostURL = "trily.hostURL"
    static let loginFlag = "trily.routeLoginFlag"
    static let userToken = "trily.userToken"
    static let userPassword = "trily.userPassword"
    static let deviceID = "trily.deviceID"
}

@MainActor
final class SeedRouteManager {
    static let shared = SeedRouteManager()

    var onRouteResolved: ((Result<SeedRouteConfiguration, SeedRouteError>) -> Void)?

    private let networkService: SeedNetworkService
    private let defaults: UserDefaults
    private let decoder: JSONDecoder

    init(
        networkService: SeedNetworkService? = nil,
        defaults: UserDefaults = .standard,
        decoder: JSONDecoder = JSONDecoder()
    ) {
        self.networkService = networkService ?? .shared
        self.defaults = defaults
        self.decoder = decoder
    }

    func request() {
        requestAppInfo { [weak self] result in
            self?.onRouteResolved?(result)
        }
    }

    func requestAppInfo(
        completion: @escaping (Result<SeedRouteConfiguration, SeedRouteError>) -> Void
    ) {
        networkService.requestData(
            "opi/v1/trilyo",
            method: .post,
            parameters: makeAppInfoParameters(),
            headers: requestHeaders()
        ) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let data):
                do {
                    let envelope = try decoder.decode(SeedRouteEnvelope.self, from: data)
                    let configuration = try routeConfiguration(from: envelope)
                    save(configuration)
                    completion(.success(configuration))
                } catch let error as SeedRouteError {
                    completion(.failure(error))
                } catch {
                    completion(.failure(.invalidResponse))
                }
            case .failure(let error):
                completion(.failure(.network(error)))
            }
        }
    }

    func login(
        account: String,
        password: String,
        completion: @escaping (Result<String?, SeedRouteError>) -> Void
    ) {
        let parameters: [String: Any] = [
            "trilya": account,
            "trilyd": password,
            "trilyn": deviceID
        ]
        networkService.requestData(
            "opi/v1/trilyl",
            method: .post,
            parameters: parameters,
            headers: requestHeaders()
        ) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let data):
                do {
                    let envelope = try decoder.decode(SeedRouteEnvelope.self, from: data)
                    let payload = try decryptedPayload(from: envelope)
                    let token = string(from: payload["token"])
                    if let token, !token.isEmpty {
                        defaults.set(token, forKey: SeedRouteDefaultsKey.userToken)
                    }
                    if let password = string(from: payload["password"]), !password.isEmpty {
                        defaults.set(password, forKey: SeedRouteDefaultsKey.userPassword)
                    }
                    completion(.success(token))
                } catch let error as SeedRouteError {
                    completion(.failure(error))
                } catch {
                    completion(.failure(.invalidResponse))
                }
            case .failure(let error):
                completion(.failure(.network(error)))
            }
        }
    }

    func reportOpenTime(
        _ time: String,
        completion: @escaping (Result<Void, SeedRouteError>) -> Void
    ) {
        networkService.requestData(
            "opi/v1/trilyt",
            method: .post,
            parameters: ["trilyo": time],
            headers: requestHeaders()
        ) { [weak self] result in
            guard let self else { return }
            completion(validateEnvelopeResult(result))
        }
    }

    func reportPayment(
        transactionNumber: String,
        orderCode: String,
        receipt: String,
        revenue: Double? = nil,
        currency: String? = nil,
        completion: @escaping (Result<Void, SeedRouteError>) -> Void
    ) {
        guard let orderData = try? JSONSerialization.data(withJSONObject: ["orderCode": orderCode]),
              let orderJSON = String(data: orderData, encoding: .utf8) else {
            completion(.failure(.invalidPayload))
            return
        }

        var parameters: [String: Any] = [
            "trilyt": transactionNumber,
            "trilyp": receipt,
            "trilyc": orderJSON
        ]
        if let revenue {
            parameters["revenue"] = revenue
        }
        if let currency, !currency.isEmpty {
            parameters["currency"] = currency
        }

        networkService.requestData(
            "opi/v1/trilyp",
            method: .post,
            parameters: parameters,
            headers: requestHeaders()
        ) { [weak self] result in
            guard let self else { return }
            completion(validateEnvelopeResult(result))
        }
    }

    func updatePushToken(_ token: String) {
        defaults.set(token, forKey: SeedRouteDefaultsKey.pushToken)
    }

    private var deviceID: String {
        if let storedValue = defaults.string(forKey: SeedRouteDefaultsKey.deviceID), !storedValue.isEmpty {
            return storedValue
        }
        let value = UIDevice.current.identifierForVendor?.uuidString ?? UUID().uuidString
        defaults.set(value, forKey: SeedRouteDefaultsKey.deviceID)
        return value
    }

    private func requestHeaders() -> [String: String] {
        [
            "Content-Type": "application/json",
            "appVersion": Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0.0",
            "deviceNo": deviceID,
            "pushToken": defaults.string(forKey: SeedRouteDefaultsKey.pushToken) ?? "",
            "loginToken": defaults.string(forKey: SeedRouteDefaultsKey.userToken) ?? "",
            "appId": Bundle.main.bundleIdentifier ?? "com.kobeOwns.Trily"
        ]
    }

    private func makeAppInfoParameters() -> [String: Any] {
        [
            "trilyd": 0,
            "trilyn": 0,
            "trilye": Locale.preferredLanguages,
            "trilys": [String](),
            "trilyt": TimeZone.current.identifier,
            "trilyk": UITextInputMode.activeInputModes.compactMap(\.primaryLanguage),
            "trilyg": 0
        ]
    }

    private func routeConfiguration(from envelope: SeedRouteEnvelope) throws -> SeedRouteConfiguration {
        let payload = try decryptedPayload(from: envelope)
        let hostText = string(from: payload["openValue"])
        return SeedRouteConfiguration(
            hostURL: hostText.flatMap(URL.init(string:)),
            requiresLogin: intValue(from: payload["loginFlag"]) == 0
        )
    }

    private func decryptedPayload(from envelope: SeedRouteEnvelope) throws -> [String: Any] {
        guard envelope.code == "0000" else {
            throw SeedRouteError.serverMessage(envelope.message ?? "The route request failed.")
        }
        guard let encryptedResult = envelope.result, !encryptedResult.isEmpty else {
            throw SeedRouteError.invalidPayload
        }

        do {
            let clearText = try SeedCipher.open(hexText: encryptedResult)
            guard let data = clearText.data(using: .utf8),
                  let payload = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                throw SeedRouteError.invalidPayload
            }
            return payload
        } catch let error as SeedRouteError {
            throw error
        } catch {
            throw SeedRouteError.cipher(error)
        }
    }

    private func validateEnvelopeResult(
        _ result: Result<Data, SeedNetworkError>
    ) -> Result<Void, SeedRouteError> {
        switch result {
        case .success(let data):
            do {
                let envelope = try decoder.decode(SeedRouteEnvelope.self, from: data)
                guard envelope.code == "0000" else {
                    return .failure(.serverMessage(envelope.message ?? "The request failed."))
                }
                return .success(())
            } catch {
                return .failure(.invalidResponse)
            }
        case .failure(let error):
            return .failure(.network(error))
        }
    }

    private func save(_ configuration: SeedRouteConfiguration) {
        defaults.set(true, forKey: SeedRouteDefaultsKey.isOpen)
        if let hostURL = configuration.hostURL {
            defaults.set(hostURL.absoluteString, forKey: SeedRouteDefaultsKey.hostURL)
        }
        defaults.set(configuration.requiresLogin ? 0 : 1, forKey: SeedRouteDefaultsKey.loginFlag)
    }

    private func string(from value: Any?) -> String? {
        if let value = value as? String {
            return value
        }
        if let value = value as? NSNumber {
            return value.stringValue
        }
        return nil
    }

    private func intValue(from value: Any?) -> Int {
        if let value = value as? Int {
            return value
        }
        if let value = value as? String {
            return Int(value) ?? 0
        }
        if let value = value as? Bool {
            return value ? 1 : 0
        }
        if let value = value as? NSNumber {
            return value.intValue
        }
        return 0
    }
}
