import Foundation

/// Builds Open-Meteo URLs and fetches data. All values requested in metric base units.
public struct OpenMeteoClient: Sendable {
    public static let currentVariables = [
        "temperature_2m", "relative_humidity_2m", "apparent_temperature", "is_day", "precipitation",
        "rain", "showers", "snowfall", "weather_code", "cloud_cover", "pressure_msl", "wind_speed_10m",
        "wind_direction_10m", "wind_gusts_10m", "visibility", "uv_index", "dew_point_2m"
    ]
    public static let hourlyVariables = [
        "temperature_2m", "apparent_temperature", "precipitation_probability", "precipitation", "rain",
        "showers", "snowfall", "weather_code", "wind_speed_10m", "wind_direction_10m", "wind_gusts_10m",
        "uv_index", "is_day", "cloud_cover", "relative_humidity_2m"
    ]
    public static let dailyVariables = [
        "weather_code", "temperature_2m_max", "temperature_2m_min", "apparent_temperature_max",
        "apparent_temperature_min", "sunrise", "sunset", "uv_index_max", "precipitation_sum", "rain_sum",
        "showers_sum", "snowfall_sum", "precipitation_probability_max", "wind_speed_10m_max",
        "wind_gusts_10m_max", "wind_direction_10m_dominant"
    ]
    public static let minutelyVariables = ["precipitation", "rain", "snowfall"]

    private let loader: HTTPDataLoading

    public init(loader: HTTPDataLoading = URLSessionLoader()) {
        self.loader = loader
    }

    public static func forecastURL(latitude: Double, longitude: Double) -> URL {
        var c = URLComponents(string: "https://api.open-meteo.com/v1/forecast")!
        c.queryItems = [
            .init(name: "latitude", value: String(format: "%.4f", latitude)),
            .init(name: "longitude", value: String(format: "%.4f", longitude)),
            .init(name: "current", value: currentVariables.joined(separator: ",")),
            .init(name: "hourly", value: hourlyVariables.joined(separator: ",")),
            .init(name: "daily", value: dailyVariables.joined(separator: ",")),
            .init(name: "minutely_15", value: minutelyVariables.joined(separator: ",")),
            .init(name: "forecast_days", value: "14"),
            .init(name: "forecast_hours", value: "48"),
            .init(name: "past_hours", value: "1"),
            .init(name: "forecast_minutely_15", value: "12"),
            .init(name: "past_minutely_15", value: "1"),
            .init(name: "timezone", value: "auto"),
            .init(name: "wind_speed_unit", value: "kmh"),
            .init(name: "temperature_unit", value: "celsius"),
            .init(name: "precipitation_unit", value: "mm")
        ]
        return c.url!
    }

    public static func airQualityURL(latitude: Double, longitude: Double) -> URL {
        var c = URLComponents(string: "https://air-quality-api.open-meteo.com/v1/air-quality")!
        c.queryItems = [
            .init(name: "latitude", value: String(format: "%.4f", latitude)),
            .init(name: "longitude", value: String(format: "%.4f", longitude)),
            .init(name: "current", value: "european_aqi,us_aqi,pm10,pm2_5,ozone,nitrogen_dioxide"),
            .init(name: "timezone", value: "auto")
        ]
        return c.url!
    }

    public static func geocodingURL(query: String, language: String, count: Int = 20) -> URL {
        var c = URLComponents(string: "https://geocoding-api.open-meteo.com/v1/search")!
        c.queryItems = [
            .init(name: "name", value: query),
            .init(name: "count", value: String(count)),
            .init(name: "language", value: language),
            .init(name: "format", value: "json")
        ]
        return c.url!
    }

    public func forecast(latitude: Double, longitude: Double, now: Date = Date()) async throws -> WeatherReport {
        do {
            let data = try await loader.data(from: Self.forecastURL(latitude: latitude, longitude: longitude))
            return try OpenMeteoParser.forecast(from: data, fetchedAt: now)
        } catch {
            throw NimbusError.from(error)
        }
    }

    /// Air quality is optional: failures return nil instead of failing the whole report.
    public func airQuality(latitude: Double, longitude: Double) async -> AirQuality? {
        guard let data = try? await loader.data(from: Self.airQualityURL(latitude: latitude, longitude: longitude)) else {
            return nil
        }
        return try? OpenMeteoParser.airQuality(from: data)
    }

    public func searchPlaces(_ query: String, language: String = "ru") async throws -> [Place] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count >= 2 else { return [] }
        do {
            let data = try await loader.data(from: Self.geocodingURL(query: trimmed, language: language))
            return try OpenMeteoParser.places(from: data)
        } catch {
            throw NimbusError.from(error)
        }
    }
}
