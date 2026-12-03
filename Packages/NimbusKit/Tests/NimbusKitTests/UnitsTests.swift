import XCTest
@testable import NimbusKit

final class UnitsTests: XCTestCase {
    func testTemperature() {
        XCTAssertEqual(UnitConverter.temperature(0, to: .fahrenheit), 32)
        XCTAssertEqual(UnitConverter.temperature(100, to: .fahrenheit), 212)
        XCTAssertEqual(UnitConverter.temperatureDelta(5, to: .fahrenheit), 9)
    }

    func testWind() {
        XCTAssertEqual(UnitConverter.windSpeed(36, to: .metersPerSecond), 10, accuracy: 0.0001)
        XCTAssertEqual(UnitConverter.windSpeed(1.609344, to: .milesPerHour), 1, accuracy: 0.0001)
    }

    func testPrecipitationAndPressure() {
        XCTAssertEqual(UnitConverter.precipitation(25.4, to: .inches), 1, accuracy: 0.0001)
        XCTAssertEqual(UnitConverter.snowfall(1, to: .millimeters), 10)
        XCTAssertEqual(UnitConverter.pressure(1013.25, to: .millimetersOfMercury), 760, accuracy: 0.1)
    }

    func testCompassAndBeaufort() {
        XCTAssertEqual(UnitConverter.compassIndex(degrees: 0), 0)
        XCTAssertEqual(UnitConverter.compassIndex(degrees: 359), 0)
        XCTAssertEqual(UnitConverter.compassIndex(degrees: 90), 4)
        XCTAssertEqual(UnitConverter.compassIndex(degrees: -90), 12)
        XCTAssertEqual(UnitConverter.beaufort(kmh: 0), 0)
        XCTAssertEqual(UnitConverter.beaufort(kmh: 40), 6)
        XCTAssertEqual(UnitConverter.beaufort(kmh: 130), 12)
    }

    func testCoordinateParsing() {
        XCTAssertEqual(Place.parseCoordinates("46.48, 30.72")?.latitude, 46.48)
        XCTAssertEqual(Place.parseCoordinates("46,48 30,72")?.longitude, 30.72)
        XCTAssertEqual(Place.parseCoordinates("46.48,30.72")?.longitude, 30.72)
        XCTAssertNil(Place.parseCoordinates("100, 30"))
        XCTAssertNil(Place.parseCoordinates("abc"))
    }

    func testAddUniquePlace() {
        var list: [Place] = []
        list.addUnique(Place(name: "A", latitude: 46.48, longitude: 30.72, source: .manual))
        let i = list.addUnique(Place(name: "A2", latitude: 46.481, longitude: 30.721, source: .openMeteo))
        XCTAssertEqual(i, 0)
        XCTAssertEqual(list.count, 1)
    }
}
