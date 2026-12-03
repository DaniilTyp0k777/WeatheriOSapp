import Foundation

public struct CurrentConditions: Codable, Equatable, Sendable {
    public var time: Date
    public var temperature: Double            // °C
    public var apparentTemperature: Double?   // °C
    public var humidity: Double?              // %
    public var dewPoint: Double?              // °C
    public var pressure: Double?              // hPa (sea level)
    public var windSpeed: Double?             // km/h
    public var windGusts: Double?             // km/h
    public var windDirection: Double?         // degrees, where the wind comes FROM
    public var cloudCover: Double?            // %
    public var visibility: Double?            // m
    public var uvIndex: Double?
    public var precipitation: Double?         // mm
    public var rain: Double?                  // mm (rain + showers)
    public var snowfall: Double?              // cm
    public var weatherCode: Int
    public var isDay: Bool

    public var condition: WeatherCondition { WeatherCondition(code: weatherCode) }

    public init(time: Date, temperature: Double, apparentTemperature: Double? = nil, humidity: Double? = nil,
                dewPoint: Double? = nil, pressure: Double? = nil, windSpeed: Double? = nil, windGusts: Double? = nil,
                windDirection: Double? = nil, cloudCover: Double? = nil, visibility: Double? = nil,
                uvIndex: Double? = nil, precipitation: Double? = nil, rain: Double? = nil, snowfall: Double? = nil,
                weatherCode: Int = 0, isDay: Bool = true) {
        self.time = time; self.temperature = temperature; self.apparentTemperature = apparentTemperature
        self.humidity = humidity; self.dewPoint = dewPoint; self.pressure = pressure; self.windSpeed = windSpeed
        self.windGusts = windGusts; self.windDirection = windDirection; self.cloudCover = cloudCover
        self.visibility = visibility; self.uvIndex = uvIndex; self.precipitation = precipitation
        self.rain = rain; self.snowfall = snowfall; self.weatherCode = weatherCode; self.isDay = isDay
    }
}

public struct HourlyPoint: Codable, Equatable, Sendable, Identifiable {
    public var id: Date { time }
    public var time: Date
    public var temperature: Double
    public var apparentTemperature: Double?
    public var precipitationProbability: Double?  // %
    public var precipitation: Double?             // mm
    public var rain: Double?                      // mm (rain + showers)
    public var snowfall: Double?                  // cm
    public var weatherCode: Int
    public var windSpeed: Double?
    public var windGusts: Double?
    public var windDirection: Double?
    public var uvIndex: Double?
    public var cloudCover: Double?
    public var humidity: Double?
    public var isDay: Bool

    public var condition: WeatherCondition { WeatherCondition(code: weatherCode) }

    public init(time: Date, temperature: Double, apparentTemperature: Double? = nil, precipitationProbability: Double? = nil,
                precipitation: Double? = nil, rain: Double? = nil, snowfall: Double? = nil, weatherCode: Int = 0,
                windSpeed: Double? = nil, windGusts: Double? = nil, windDirection: Double? = nil, uvIndex: Double? = nil,
                cloudCover: Double? = nil, humidity: Double? = nil, isDay: Bool = true) {
        self.time = time; self.temperature = temperature; self.apparentTemperature = apparentTemperature
        self.precipitationProbability = precipitationProbability; self.precipitation = precipitation
        self.rain = rain; self.snowfall = snowfall; self.weatherCode = weatherCode; self.windSpeed = windSpeed
        self.windGusts = windGusts; self.windDirection = windDirection; self.uvIndex = uvIndex
        self.cloudCover = cloudCover; self.humidity = humidity; self.isDay = isDay
    }
}

public struct DailyPoint: Codable, Equatable, Sendable, Identifiable {
    public var id: Date { date }
    public var date: Date                         // local midnight
    public var weatherCode: Int
    public var temperatureMax: Double
    public var temperatureMin: Double
    public var apparentTemperatureMax: Double?
    public var apparentTemperatureMin: Double?
    public var sunrise: Date?
    public var sunset: Date?
    public var uvIndexMax: Double?
    public var precipitationSum: Double?          // mm
    public var rainSum: Double?                   // mm (rain + showers)
    public var snowfallSum: Double?               // cm
    public var precipitationProbabilityMax: Double?
    public var windSpeedMax: Double?
    public var windGustsMax: Double?
    public var windDirectionDominant: Double?

    public var condition: WeatherCondition { WeatherCondition(code: weatherCode) }
    public var moon: MoonPhase { MoonPhase(date: date.addingTimeInterval(12 * 3600)) }

    public init(date: Date, weatherCode: Int, temperatureMax: Double, temperatureMin: Double,
                apparentTemperatureMax: Double? = nil, apparentTemperatureMin: Double? = nil,
                sunrise: Date? = nil, sunset: Date? = nil, uvIndexMax: Double? = nil, precipitationSum: Double? = nil,
                rainSum: Double? = nil, snowfallSum: Double? = nil, precipitationProbabilityMax: Double? = nil,
                windSpeedMax: Double? = nil, windGustsMax: Double? = nil, windDirectionDominant: Double? = nil) {
        self.date = date; self.weatherCode = weatherCode; self.temperatureMax = temperatureMax
        self.temperatureMin = temperatureMin; self.apparentTemperatureMax = apparentTemperatureMax
        self.apparentTemperatureMin = apparentTemperatureMin; self.sunrise = sunrise; self.sunset = sunset
        self.uvIndexMax = uvIndexMax; self.precipitationSum = precipitationSum; self.rainSum = rainSum
        self.snowfallSum = snowfallSum; self.precipitationProbabilityMax = precipitationProbabilityMax
        self.windSpeedMax = windSpeedMax; self.windGustsMax = windGustsMax
        self.windDirectionDominant = windDirectionDominant
    }
}

public struct MinutelyPoint: Codable, Equatable, Sendable, Identifiable {
    public var id: Date { time }
    public var time: Date
    public var precipitation: Double   // mm per 15 min
    public var rain: Double            // mm per 15 min
    public var snowfall: Double        // cm per 15 min

    public init(time: Date, precipitation: Double, rain: Double = 0, snowfall: Double = 0) {
        self.time = time; self.precipitation = precipitation; self.rain = rain; self.snowfall = snowfall
    }
}

public struct AirQuality: Codable, Equatable, Sendable {
    public var europeanAQI: Double?
    public var usAQI: Double?
    public var pm2_5: Double?
    public var pm10: Double?
    public var ozone: Double?
    public var nitrogenDioxide: Double?

    public init(europeanAQI: Double? = nil, usAQI: Double? = nil, pm2_5: Double? = nil, pm10: Double? = nil,
                ozone: Double? = nil, nitrogenDioxide: Double? = nil) {
        self.europeanAQI = europeanAQI; self.usAQI = usAQI; self.pm2_5 = pm2_5; self.pm10 = pm10
        self.ozone = ozone; self.nitrogenDioxide = nitrogenDioxide
    }

    /// European AQI bands.
    public enum Level: Int, Codable, Sendable, CaseIterable {
        case good, fair, moderate, poor, veryPoor, extremelyPoor
    }

    public var level: Level? {
        guard let aqi = europeanAQI else { return nil }
        switch aqi {
        case ..<20: return .good
        case ..<40: return .fair
        case ..<60: return .moderate
        case ..<80: return .poor
        case ..<100: return .veryPoor
        default: return .extremelyPoor
        }
    }
}

/// Everything the UI needs for one place.
public struct WeatherReport: Codable, Equatable, Sendable {
    public var latitude: Double
    public var longitude: Double
    public var timeZoneIdentifier: String
    public var utcOffsetSeconds: Int
    public var fetchedAt: Date
    public var current: CurrentConditions
    public var hourly: [HourlyPoint]
    public var daily: [DailyPoint]
    public var minutely: [MinutelyPoint]
    public var airQuality: AirQuality?

    public init(latitude: Double, longitude: Double, timeZoneIdentifier: String, utcOffsetSeconds: Int,
                fetchedAt: Date, current: CurrentConditions, hourly: [HourlyPoint], daily: [DailyPoint],
                minutely: [MinutelyPoint], airQuality: AirQuality? = nil) {
        self.latitude = latitude; self.longitude = longitude; self.timeZoneIdentifier = timeZoneIdentifier
        self.utcOffsetSeconds = utcOffsetSeconds; self.fetchedAt = fetchedAt; self.current = current
        self.hourly = hourly; self.daily = daily; self.minutely = minutely; self.airQuality = airQuality
    }

    public var timeZone: TimeZone {
        TimeZone(identifier: timeZoneIdentifier) ?? TimeZone(secondsFromGMT: utcOffsetSeconds) ?? .current
    }

    /// Today's daily entry (first day in the forecast).
    public var today: DailyPoint? { daily.first }

    /// Hourly points from the current hour onward, limited to `hours`.
    public func upcomingHours(from now: Date = Date(), hours: Int = 48) -> [HourlyPoint] {
        let start = now.addingTimeInterval(-3600)
        return Array(hourly.filter { $0.time > start }.prefix(hours))
    }
}
