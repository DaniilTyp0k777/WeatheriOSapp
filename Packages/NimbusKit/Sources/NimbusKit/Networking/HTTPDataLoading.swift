import Foundation

public protocol HTTPDataLoading: Sendable {
    func data(from url: URL) async throws -> Data
}

public struct URLSessionLoader: HTTPDataLoading {
    private let session: URLSession

    public init(session: URLSession = URLSessionLoader.makeSession()) {
        self.session = session
    }

    public static func makeSession() -> URLSession {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 15
        config.waitsForConnectivity = false
        config.requestCachePolicy = .reloadIgnoringLocalCacheData
        return URLSession(configuration: config)
    }

    public func data(from url: URL) async throws -> Data {
        let (data, response) = try await session.data(from: url)
        if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
            if let apiError = try? JSONDecoder().decode(OpenMeteoAPIError.self, from: data) {
                throw NimbusError.server(reason: apiError.reason)
            }
            throw NimbusError.http(status: http.statusCode)
        }
        return data
    }
}

struct OpenMeteoAPIError: Decodable {
    let error: Bool
    let reason: String
}
