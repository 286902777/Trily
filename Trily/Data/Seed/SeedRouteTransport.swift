import Foundation

enum SeedTransportError: LocalizedError {
    case malformedEndpoint(String)
    case invalidPayload
    case encryptionFailed(Error)
    case noResponse
    case rejected(statusCode: Int, reason: String?)
    case connectionFailed(Error)

    var errorDescription: String? {
        switch self {
        case .malformedEndpoint(let path):
            "Invalid route endpoint: \(path)"
        case .invalidPayload:
            "The route request payload is invalid."
        case .encryptionFailed:
            "Failed to protect the route request."
        case .noResponse:
            "The route server returned no data."
        case .rejected(let statusCode, let reason):
            reason ?? "The route request was rejected (\(statusCode))."
        case .connectionFailed(let error):
            error.localizedDescription
        }
    }
}

final class SeedRouteTransport {
    static let shared = SeedRouteTransport()

    private let rootURL: URL
    private let session: URLSession
    private let callbackQueue: DispatchQueue

    init(
        rootURL: URL = URL(string: "https://opi.ra7hhtxf.link/")!,
        session: URLSession = .shared,
        callbackQueue: DispatchQueue = .main
    ) {
        self.rootURL = rootURL
        self.session = session
        self.callbackQueue = callbackQueue
    }

    @discardableResult
    func send(
        path: String,
        parameters: [String: Any],
        headers: [String: String],
        completion: @escaping (Result<Data, SeedTransportError>) -> Void
    ) -> URLSessionDataTask? {
        let request: URLRequest
        do {
            request = try makeRequest(path: path, parameters: parameters, headers: headers)
        } catch let error as SeedTransportError {
            finish(.failure(error), completion: completion)
            return nil
        } catch {
            finish(.failure(.connectionFailed(error)), completion: completion)
            return nil
        }

        let callbackQueue = callbackQueue
        let task = session.dataTask(with: request) { data, response, error in
            let result = Self.read(data: data, response: response, error: error)
            callbackQueue.async {
                completion(result)
            }
        }
        task.resume()
        return task
    }

    private func makeRequest(
        path: String,
        parameters: [String: Any],
        headers: [String: String]
    ) throws -> URLRequest {
        let trimmedPath = path.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedPath.isEmpty,
              let endpoint = URL(string: trimmedPath, relativeTo: rootURL)?.absoluteURL else {
            throw SeedTransportError.malformedEndpoint(path)
        }
        guard JSONSerialization.isValidJSONObject(parameters) else {
            throw SeedTransportError.invalidPayload
        }

        let jsonData = try JSONSerialization.data(withJSONObject: parameters)
        guard let json = String(data: jsonData, encoding: .utf8) else {
            throw SeedTransportError.invalidPayload
        }

        let encryptedText: String
        do {
            encryptedText = try SeedCipher.seal(text: json)
        } catch {
            throw SeedTransportError.encryptionFailed(error)
        }

        var request = URLRequest(url: endpoint, timeoutInterval: 30)
        request.httpMethod = "POST"
        request.httpBody = Data(encryptedText.utf8)
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        headers.forEach { name, value in
            request.setValue(value, forHTTPHeaderField: name)
        }
        return request
    }

    private static func read(
        data: Data?,
        response: URLResponse?,
        error: Error?
    ) -> Result<Data, SeedTransportError> {
        if let error {
            return .failure(.connectionFailed(error))
        }
        guard let httpResponse = response as? HTTPURLResponse else {
            return .failure(.noResponse)
        }

        let payload = data ?? Data()
        guard (200...299).contains(httpResponse.statusCode) else {
            return .failure(.rejected(
                statusCode: httpResponse.statusCode,
                reason: rejectionReason(from: payload)
            ))
        }
        return payload.isEmpty ? .failure(.noResponse) : .success(payload)
    }

    private static func rejectionReason(from data: Data) -> String? {
        guard !data.isEmpty else { return nil }
        if let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            return (object["note"] ?? object["error"]) as? String
        }
        return String(data: data, encoding: .utf8)
    }

    private func finish(
        _ result: Result<Data, SeedTransportError>,
        completion: @escaping (Result<Data, SeedTransportError>) -> Void
    ) {
        callbackQueue.async {
            completion(result)
        }
    }
}
