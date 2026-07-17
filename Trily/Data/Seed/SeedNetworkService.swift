import Foundation

typealias SeedNetworkCompletion<T> = (Result<T, SeedNetworkError>) -> Void

enum SeedHTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case patch = "PATCH"
    case delete = "DELETE"
}

enum SeedNetworkEnvironment {
    case debug
    case release

    static var current: SeedNetworkEnvironment {
        #if DEBUG
        return .debug
        #else
        return .release
        #endif
    }

    var baseURL: URL {
        switch self {
        case .debug, .release:
            return URL(string: "https://opi.ra7hhtxf.link/")!
        }
    }
}

enum SeedNetworkError: LocalizedError {
    case invalidURL(String)
    case emptyResponse
    case invalidParameters
    case decodingFailed(Error)
    case encryptionFailed(Error)
    case serverError(statusCode: Int, message: String?)
    case underlying(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL(let path):
            return "Invalid request URL: \(path)"
        case .emptyResponse:
            return "The server returned an empty response."
        case .invalidParameters:
            return "Invalid request parameters."
        case .decodingFailed:
            return "Failed to parse the server response."
        case .encryptionFailed:
            return "Failed to encrypt the request parameters."
        case .serverError(let statusCode, let message):
            return message ?? "Request failed with status code \(statusCode)."
        case .underlying(let error):
            return error.localizedDescription
        }
    }
}

final class SeedNetworkService {
    static let shared = SeedNetworkService()

    let environment: SeedNetworkEnvironment

    private let session: URLSession
    private let decoder: JSONDecoder
    private let callbackQueue: DispatchQueue

    var baseURL: URL {
        environment.baseURL
    }

    init(
        environment: SeedNetworkEnvironment = .current,
        session: URLSession = .shared,
        decoder: JSONDecoder = JSONDecoder(),
        callbackQueue: DispatchQueue = .main
    ) {
        self.environment = environment
        self.session = session
        self.decoder = decoder
        self.callbackQueue = callbackQueue
    }

    @discardableResult
    func get<T: Decodable>(
        _ path: String,
        parameters: [String: Any]? = nil,
        headers: [String: String]? = nil,
        completion: @escaping SeedNetworkCompletion<T>
    ) -> URLSessionDataTask? {
        request(
            path,
            method: .get,
            parameters: parameters,
            headers: headers,
            completion: completion
        )
    }

    @discardableResult
    func post<T: Decodable>(
        _ path: String,
        parameters: [String: Any]? = nil,
        headers: [String: String]? = nil,
        completion: @escaping SeedNetworkCompletion<T>
    ) -> URLSessionDataTask? {
        request(
            path,
            method: .post,
            parameters: parameters,
            headers: headers,
            completion: completion
        )
    }

    @discardableResult
    func request<T: Decodable>(
        _ path: String,
        method: SeedHTTPMethod = .get,
        parameters: [String: Any]? = nil,
        headers: [String: String]? = nil,
        completion: @escaping SeedNetworkCompletion<T>
    ) -> URLSessionDataTask? {
        switch makeRequest(path, method: method, parameters: parameters, headers: headers) {
        case .success(let request):
            let task = session.dataTask(with: request) { [weak self] data, response, error in
                self?.handleResponse(
                    data: data,
                    response: response,
                    error: error,
                    completion: completion
                )
            }
            task.resume()
            return task
        case .failure(let error):
            complete(.failure(error), completion: completion)
            return nil
        }
    }

    @discardableResult
    func requestData(
        _ path: String,
        method: SeedHTTPMethod = .get,
        parameters: [String: Any]? = nil,
        headers: [String: String]? = nil,
        completion: @escaping SeedNetworkCompletion<Data>
    ) -> URLSessionDataTask? {
        switch makeRequest(path, method: method, parameters: parameters, headers: headers) {
        case .success(let request):
            let task = session.dataTask(with: request) { [weak self] data, response, error in
                self?.handleDataResponse(
                    data: data,
                    response: response,
                    error: error,
                    completion: completion
                )
            }
            task.resume()
            return task
        case .failure(let error):
            complete(.failure(error), completion: completion)
            return nil
        }
    }

    private func makeURL(_ path: String) -> URL? {
        let trimmedPath = path.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedPath.isEmpty else { return baseURL }

        if let absoluteURL = URL(string: trimmedPath), absoluteURL.scheme != nil {
            return absoluteURL
        }
        return URL(string: trimmedPath, relativeTo: baseURL)?.absoluteURL
    }

    private func makeRequest(
        _ path: String,
        method: SeedHTTPMethod,
        parameters: [String: Any]?,
        headers: [String: String]?
    ) -> Result<URLRequest, SeedNetworkError> {
        guard let url = makeURL(path) else {
            return .failure(.invalidURL(path))
        }

        var requestURL = url
        if method == .get, let parameters {
            guard var components = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
                return .failure(.invalidURL(path))
            }
            components.queryItems = (components.queryItems ?? []) + makeQueryItems(from: parameters)
            guard let urlWithQuery = components.url else {
                return .failure(.invalidParameters)
            }
            requestURL = urlWithQuery
        }

        var request = URLRequest(url: requestURL)
        request.httpMethod = method.rawValue
        request.timeoutInterval = 30
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        headers?.forEach { request.setValue($1, forHTTPHeaderField: $0) }

        if method != .get, let parameters {
            guard JSONSerialization.isValidJSONObject(parameters) else {
                return .failure(.invalidParameters)
            }

            do {
                let jsonData = try JSONSerialization.data(withJSONObject: parameters)
                guard let jsonText = String(data: jsonData, encoding: .utf8),
                      let body = try SeedCipher.seal(text: jsonText).data(using: .utf8) else {
                    return .failure(.invalidParameters)
                }
                request.httpBody = body
            } catch let error as SeedCipher.CipherError {
                return .failure(.encryptionFailed(error))
            } catch {
                return .failure(.invalidParameters)
            }
        }

        return .success(request)
    }

    private func makeQueryItems(from parameters: [String: Any]) -> [URLQueryItem] {
        parameters
            .sorted { $0.key < $1.key }
            .map { URLQueryItem(name: $0.key, value: String(describing: $0.value)) }
    }

    private func handleResponse<T: Decodable>(
        data: Data?,
        response: URLResponse?,
        error: Error?,
        completion: @escaping SeedNetworkCompletion<T>
    ) {
        switch validate(data: data, response: response, error: error) {
        case .success(let data):
            do {
                complete(.success(try decoder.decode(T.self, from: data)), completion: completion)
            } catch {
                complete(.failure(.decodingFailed(error)), completion: completion)
            }
        case .failure(let error):
            complete(.failure(error), completion: completion)
        }
    }

    private func handleDataResponse(
        data: Data?,
        response: URLResponse?,
        error: Error?,
        completion: @escaping SeedNetworkCompletion<Data>
    ) {
        complete(validate(data: data, response: response, error: error), completion: completion)
    }

    private func validate(
        data: Data?,
        response: URLResponse?,
        error: Error?
    ) -> Result<Data, SeedNetworkError> {
        if let error {
            return .failure(.underlying(error))
        }
        guard let httpResponse = response as? HTTPURLResponse else {
            return .failure(.emptyResponse)
        }

        let responseData = data ?? Data()
        guard (200..<300).contains(httpResponse.statusCode) else {
            return .failure(.serverError(
                statusCode: httpResponse.statusCode,
                message: serverMessage(from: responseData)
            ))
        }
        guard !responseData.isEmpty else {
            return .failure(.emptyResponse)
        }
        return .success(responseData)
    }

    private func complete<T>(
        _ result: Result<T, SeedNetworkError>,
        completion: @escaping SeedNetworkCompletion<T>
    ) {
        callbackQueue.async {
            completion(result)
        }
    }

    private func serverMessage(from data: Data) -> String? {
        guard !data.isEmpty else { return nil }
        if let jsonObject = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            return jsonObject["message"] as? String ?? jsonObject["error"] as? String
        }
        return String(data: data, encoding: .utf8)
    }
}
