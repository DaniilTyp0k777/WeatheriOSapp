import Foundation

/// Combines network, cache and offline fallback.
public actor WeatherService {
    public enum Freshness: Equatable, Sendable {
        case live
        /// Shown from cache because the network failed.
        case cached(savedAt: Date, error: NimbusError)
    }

    public struct Result: Sendable {
        public var report: WeatherReport
        public var freshness: Freshness
    }

    private let client: OpenMeteoClient
    private let cache: ReportCache
    /// Reports younger than this are served from cache without hitting the network.
    public let freshInterval: TimeInterval

    public init(client: OpenMeteoClient = OpenMeteoClient(), cache: ReportCache = ReportCache(), freshInterval: TimeInterval = 10 * 60) {
        self.client = client
        self.cache = cache
        self.freshInterval = freshInterval
    }

    /// Instant cached value for first paint (may be stale).
    public func cachedReport(for place: Place) async -> ReportCache.Entry? {
        await cache.entry(for: place.cacheKey)
    }

    public func report(for place: Place, forceRefresh: Bool = false, now: Date = Date()) async throws -> Result {
        if !forceRefresh, let entry = await cache.entry(for: place.cacheKey),
           now.timeIntervalSince(entry.savedAt) < freshInterval {
            return Result(report: entry.report, freshness: .live)
        }
        do {
            async let forecast = client.forecast(latitude: place.latitude, longitude: place.longitude, now: now)
            async let air = client.airQuality(latitude: place.latitude, longitude: place.longitude)
            var report = try await forecast
            report.airQuality = await air
            await cache.store(report, for: place.cacheKey, at: now)
            return Result(report: report, freshness: .live)
        } catch {
            let nimbusError = NimbusError.from(error)
            if let entry = await cache.entry(for: place.cacheKey) {
                return Result(report: entry.report, freshness: .cached(savedAt: entry.savedAt, error: nimbusError))
            }
            throw nimbusError
        }
    }
}
