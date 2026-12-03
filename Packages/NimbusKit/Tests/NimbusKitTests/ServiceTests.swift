import XCTest
@testable import NimbusKit

final class ServiceTests: XCTestCase {
    private var tempDir: URL!

    override func setUp() {
        super.setUp()
        tempDir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    }

    override func tearDown() {
        try? FileManager.default.removeItem(at: tempDir)
        super.tearDown()
    }

    private let place = Place(name: "Одесса", latitude: 46.48, longitude: 30.72, source: .openMeteo)

    func testLiveFetchStoresCacheAndAddsAirQuality() async throws {
        let loader = MockLoader { url in
            if url.host?.contains("air-quality") == true {
                return Data(#"{"current":{"time":"2026-12-03T14:00","european_aqi":25}}"#.utf8)
            }
            return Data(Fixtures.forecastJSON.utf8)
        }
        let cache = ReportCache(directory: tempDir)
        let service = WeatherService(client: OpenMeteoClient(loader: loader), cache: cache)
        let result = try await service.report(for: place, now: Fixtures.now)
        XCTAssertEqual(result.freshness, .live)
        XCTAssertEqual(result.report.airQuality?.level, .fair)
        let cached = await cache.entry(for: place.cacheKey)
        XCTAssertNotNil(cached)
    }

    func testOfflineFallsBackToCache() async throws {
        let cache = ReportCache(directory: tempDir)
        let report = try Fixtures.report()
        await cache.store(report, for: place.cacheKey, at: Fixtures.now.addingTimeInterval(-3600))
        let offline = MockLoader { _ in throw URLError(.notConnectedToInternet) }
        let service = WeatherService(client: OpenMeteoClient(loader: offline), cache: cache)
        let result = try await service.report(for: place, now: Fixtures.now)
        XCTAssertEqual(result.freshness, .cached(savedAt: Fixtures.now.addingTimeInterval(-3600), error: .offline))
    }

    func testOfflineWithoutCacheThrows() async {
        let offline = MockLoader { _ in throw URLError(.notConnectedToInternet) }
        let service = WeatherService(client: OpenMeteoClient(loader: offline), cache: ReportCache(directory: tempDir))
        do {
            _ = try await service.report(for: place, now: Fixtures.now)
            XCTFail("expected error")
        } catch {
            XCTAssertEqual(error as? NimbusError, .offline)
        }
    }

    func testFreshCacheSkipsNetwork() async throws {
        let cache = ReportCache(directory: tempDir)
        await cache.store(try Fixtures.report(), for: place.cacheKey, at: Fixtures.now.addingTimeInterval(-60))
        let failing = MockLoader { _ in XCTFail("network should not be called"); throw URLError(.badURL) }
        let service = WeatherService(client: OpenMeteoClient(loader: failing), cache: cache)
        let result = try await service.report(for: place, now: Fixtures.now)
        XCTAssertEqual(result.freshness, .live)
    }

    func testCachePersistsAcrossInstances() async throws {
        await ReportCache(directory: tempDir).store(try Fixtures.report(), for: "k", at: Fixtures.now)
        let reloaded = await ReportCache(directory: tempDir).entry(for: "k")
        XCTAssertEqual(reloaded?.report.current.temperature, 2.0)
        XCTAssertEqual(reloaded?.savedAt, Fixtures.now)
    }

    func testPlaceRepositoryRoundTrip() throws {
        try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
        let repo = PlaceRepository(fileURL: tempDir.appendingPathComponent("places.json"))
        XCTAssertEqual(repo.load(), [])
        let places = [place, Place(name: "Село", latitude: 47, longitude: 30, source: .manual)]
        try repo.save(places)
        XCTAssertEqual(repo.load(), places)
    }
}
