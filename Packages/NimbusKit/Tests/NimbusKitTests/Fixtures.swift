import Foundation
@testable import NimbusKit

enum Fixtures {
    static let forecastJSON = """
    {
      "latitude": 46.48, "longitude": 30.72, "timezone": "Europe/Kyiv", "utc_offset_seconds": 7200,
      "current": {
        "time": "2026-12-03T14:00", "interval": 900,
        "temperature_2m": 2.0, "apparent_temperature": -3.5, "relative_humidity_2m": 80,
        "dew_point_2m": -1.0, "pressure_msl": 1013.0, "wind_speed_10m": 25.0, "wind_gusts_10m": 55.0,
        "wind_direction_10m": 315, "cloud_cover": 90, "visibility": 800, "uv_index": 0.5,
        "precipitation": 0.0, "rain": 0.0, "showers": 0.0, "snowfall": 0.0,
        "weather_code": 3, "is_day": 1
      },
      "hourly": {
        "time": ["2026-12-03T14:00", "2026-12-03T15:00", "2026-12-03T16:00"],
        "temperature_2m": [2.0, 1.5, null],
        "apparent_temperature": [-3.5, -4.0, -4.2],
        "precipitation_probability": [10, 70, 80],
        "precipitation": [0.0, 0.6, 1.2],
        "rain": [0.0, 0.4, 1.0],
        "showers": [0.0, 0.2, 0.0],
        "snowfall": [0.0, 0.0, 0.0],
        "weather_code": [3, 61, 63],
        "is_day": [1, 1, 0]
      },
      "daily": {
        "time": ["2026-12-03", "2026-12-04"],
        "weather_code": [61, 71],
        "temperature_2m_max": [3.0, -3.0],
        "temperature_2m_min": [0.5, -6.0],
        "sunrise": ["2026-12-03T07:31", "2026-12-04T07:32"],
        "sunset": ["2026-12-03T16:10", "2026-12-04T16:10"],
        "uv_index_max": [1.0, 0.8],
        "precipitation_sum": [2.0, 3.0],
        "rain_sum": [1.5, 0.0],
        "showers_sum": [0.5, 0.0],
        "snowfall_sum": [0.0, 2.1],
        "precipitation_probability_max": [80, 60]
      },
      "minutely_15": {
        "time": ["2026-12-03T14:00", "2026-12-03T14:15", "2026-12-03T14:30", "2026-12-03T14:45", "2026-12-03T15:00"],
        "precipitation": [0.0, 0.0, 0.3, 0.5, 0.0],
        "rain": [0.0, 0.0, 0.3, 0.5, 0.0],
        "snowfall": [0.0, 0.0, 0.0, 0.0, 0.0]
      }
    }
    """

    static let geocodingJSON = """
    {"results":[{"id":698740,"name":"Одесса","latitude":46.47747,"longitude":30.73262,"country":"Украина",
    "country_code":"UA","admin1":"Одесская область","timezone":"Europe/Kyiv","population":1015826,"feature_code":"PPLA"},
    {"id":1,"name":"Малая Деревня","latitude":47.1,"longitude":30.1,"country":"Украина","country_code":"UA"}]}
    """

    static func report() throws -> WeatherReport {
        try OpenMeteoParser.forecast(from: Data(forecastJSON.utf8), fetchedAt: Date(timeIntervalSince1970: 0))
    }

    /// 2026-12-03 14:00 in Kyiv (UTC+2) = 12:00 UTC.
    static let now: Date = {
        var c = DateComponents()
        c.year = 2026; c.month = 12; c.day = 3; c.hour = 12; c.minute = 0
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "UTC")!
        return cal.date(from: c)!
    }()
}

struct MockLoader: HTTPDataLoading {
    let handler: @Sendable (URL) throws -> Data
    func data(from url: URL) async throws -> Data { try handler(url) }
}
