import XCTest
@testable import NimbusKit

final class InsightsTests: XCTestCase {
    private func point(_ minutes: Double, _ mm: Double, snow: Double = 0) -> MinutelyPoint {
        MinutelyPoint(time: Fixtures.now.addingTimeInterval(minutes * 60), precipitation: mm, rain: snow > 0 ? 0 : mm, snowfall: snow)
    }

    func testRainStartsIn() {
        let pts = [point(0, 0), point(15, 0), point(30, 0.3), point(45, 0.5)]
        XCTAssertEqual(PrecipitationNowcast.evaluate(pts, now: Fixtures.now), .startsIn(minutes: 30, kind: .rain))
    }

    func testOngoingRainEnds() {
        let pts = [point(0, 0.4), point(15, 0.2), point(30, 0)]
        XCTAssertEqual(PrecipitationNowcast.evaluate(pts, now: Fixtures.now), .ongoing(kind: .rain, endsInMinutes: 30))
    }

    func testSnowNowcast() {
        let pts = [point(0, 0), point(15, 0.2, snow: 0.3)]
        XCTAssertEqual(PrecipitationNowcast.evaluate(pts, now: Fixtures.now), .startsIn(minutes: 15, kind: .snow))
    }

    func testDryNowcast() {
        XCTAssertEqual(PrecipitationNowcast.evaluate([point(0, 0), point(15, 0.05)], now: Fixtures.now), .none)
        XCTAssertEqual(PrecipitationNowcast.evaluate([], now: Fixtures.now), .none)
    }

    func testInsightsFromFixture() throws {
        let r = try Fixtures.report()
        let insights = WeatherInsights.make(for: r, now: Fixtures.now)
        XCTAssertEqual(insights.first, .precipitation(.startsIn(minutes: 30, kind: .rain)))
        XCTAssertTrue(insights.contains(.feelsColder(degrees: 5.5, reason: .wind)))
        XCTAssertTrue(insights.contains(.strongGusts(kmh: 55)))
        XCTAssertTrue(insights.contains(.lowVisibility(meters: 800)))
        XCTAssertTrue(insights.contains(.frostTonight(minimum: -6)))
        XCTAssertTrue(insights.contains(.tomorrowColder(degrees: 6)))
    }

    func testMoonPhase() {
        // New moon: 2024-04-08 18:21 UTC; full moon: 2024-04-23 23:49 UTC.
        let newMoon = MoonPhase(date: Date(timeIntervalSince1970: 1_712_600_460))
        XCTAssertEqual(newMoon.name, .newMoon)
        XCTAssertLessThan(newMoon.illumination, 0.02)
        let fullMoon = MoonPhase(date: Date(timeIntervalSince1970: 1_713_916_140))
        XCTAssertEqual(fullMoon.name, .fullMoon)
        XCTAssertGreaterThan(fullMoon.illumination, 0.97)
    }

    func testAirQualityLevel() {
        XCTAssertEqual(AirQuality(europeanAQI: 10).level, .good)
        XCTAssertEqual(AirQuality(europeanAQI: 85).level, .veryPoor)
        XCTAssertNil(AirQuality().level)
    }

    func testWeatherCodes() {
        XCTAssertEqual(WeatherCondition(code: 0).family, .clear)
        XCTAssertEqual(WeatherCondition(code: 75).family, .snow)
        XCTAssertEqual(WeatherCondition(code: 99), .thunderstormHail)
        XCTAssertEqual(WeatherCondition(code: 0).symbolName(isDay: false), "moon.stars.fill")
    }
}
