import XCTest
@testable import NimbusKit

final class ParserTests: XCTestCase {
    func testParsesCurrentConditions() throws {
        let r = try Fixtures.report()
        XCTAssertEqual(r.timeZoneIdentifier, "Europe/Kyiv")
        XCTAssertEqual(r.current.time, Fixtures.now)
        XCTAssertEqual(r.current.temperature, 2.0)
        XCTAssertEqual(r.current.apparentTemperature, -3.5)
        XCTAssertEqual(r.current.windGusts, 55)
        XCTAssertEqual(r.current.visibility, 800)
        XCTAssertEqual(r.current.rain, 0)
        XCTAssertEqual(r.current.condition, .overcast)
        XCTAssertTrue(r.current.isDay)
    }

    func testHourlySkipsMissingTemperatureAndSumsShowers() throws {
        let r = try Fixtures.report()
        XCTAssertEqual(r.hourly.count, 2)
        XCTAssertEqual(r.hourly[1].rain ?? 0, 0.6, accuracy: 0.0001)
        XCTAssertEqual(r.hourly[1].precipitationProbability, 70)
        XCTAssertEqual(r.hourly[1].condition, .rain)
    }

    func testDaily() throws {
        let r = try Fixtures.report()
        XCTAssertEqual(r.daily.count, 2)
        XCTAssertEqual(r.daily[0].rainSum ?? 0, 2.0, accuracy: 0.0001)
        XCTAssertEqual(r.daily[1].snowfallSum, 2.1)
        XCTAssertNil(r.daily[0].windSpeedMax)
        let sunrise = try XCTUnwrap(r.daily[0].sunrise)
        // 07:31 Kyiv = 05:31 UTC
        XCTAssertEqual(sunrise.timeIntervalSince(Fixtures.now), -(6 * 3600 + 29 * 60))
    }

    func testMinutely() throws {
        let r = try Fixtures.report()
        XCTAssertEqual(r.minutely.count, 5)
        XCTAssertEqual(r.minutely[3].precipitation, 0.5)
    }

    func testGeocoding() throws {
        let places = try OpenMeteoParser.places(from: Data(Fixtures.geocodingJSON.utf8))
        XCTAssertEqual(places.count, 2)
        XCTAssertEqual(places[0].id, "om-698740")
        XCTAssertEqual(places[0].subtitle, "Одесская область, Украина")
        XCTAssertEqual(places[1].subtitle, "Украина")
        XCTAssertEqual(try OpenMeteoParser.places(from: Data("{}".utf8)), [])
    }

    func testBrokenJSONThrowsDecoding() {
        XCTAssertThrowsError(try OpenMeteoParser.forecast(from: Data("{\"a\":1}".utf8))) { error in
            guard case NimbusError.decoding = error else { return XCTFail("expected decoding error") }
        }
    }

    func testForecastURLContainsRequiredParameters() {
        let url = OpenMeteoClient.forecastURL(latitude: 46.48, longitude: 30.72).absoluteString
        for p in ["latitude=46.4800", "forecast_days=14", "forecast_hours=48", "minutely_15=", "timezone=auto", "dew_point_2m", "visibility"] {
            XCTAssertTrue(url.contains(p), "missing \(p)")
        }
    }
}
