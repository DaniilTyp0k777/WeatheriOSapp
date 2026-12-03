import Foundation

public enum NimbusError: Error, Equatable, Sendable {
    case offline
    case timeout
    case http(status: Int)
    case server(reason: String)
    case decoding(String)
    case noCachedData

    static func from(_ error: Error) -> NimbusError {
        if let e = error as? NimbusError { return e }
        if let url = error as? URLError {
            switch url.code {
            case .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed,
                 .internationalRoamingOff, .cannotFindHost, .cannotConnectToHost, .dnsLookupFailed:
                return .offline
            case .timedOut: return .timeout
            default: return .server(reason: url.localizedDescription)
            }
        }
        if error is DecodingError { return .decoding(String(describing: error)) }
        return .server(reason: error.localizedDescription)
    }

    /// Whether showing cached data makes sense.
    public var isConnectivityProblem: Bool {
        switch self {
        case .offline, .timeout: return true
        case .http(let status): return status >= 500
        default: return false
        }
    }
}
