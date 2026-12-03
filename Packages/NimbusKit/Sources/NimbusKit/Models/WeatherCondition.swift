import Foundation

/// WMO weather interpretation codes (Open-Meteo `weather_code`).
public enum WeatherCondition: String, Codable, Sendable, CaseIterable {
    case clear, mainlyClear, partlyCloudy, overcast, fog
    case drizzle, freezingDrizzle, rain, freezingRain, showers
    case snow, snowGrains, snowShowers
    case thunderstorm, thunderstormHail

    public init(code: Int) {
        switch code {
        case 0: self = .clear
        case 1: self = .mainlyClear
        case 2: self = .partlyCloudy
        case 3: self = .overcast
        case 45, 48: self = .fog
        case 51, 53, 55: self = .drizzle
        case 56, 57: self = .freezingDrizzle
        case 61, 63, 65: self = .rain
        case 66, 67: self = .freezingRain
        case 71, 73, 75: self = .snow
        case 77: self = .snowGrains
        case 80, 81, 82: self = .showers
        case 85, 86: self = .snowShowers
        case 95: self = .thunderstorm
        case 96, 99: self = .thunderstormHail
        default: self = .overcast
        }
    }

    /// Broad family used for backgrounds and particles.
    public enum Family: String, Sendable {
        case clear, cloudy, fog, rain, snow, storm
    }

    public var family: Family {
        switch self {
        case .clear, .mainlyClear: return .clear
        case .partlyCloudy, .overcast: return .cloudy
        case .fog: return .fog
        case .drizzle, .freezingDrizzle, .rain, .freezingRain, .showers: return .rain
        case .snow, .snowGrains, .snowShowers: return .snow
        case .thunderstorm, .thunderstormHail: return .storm
        }
    }

    /// SF Symbol name (multicolor-friendly).
    public func symbolName(isDay: Bool) -> String {
        switch self {
        case .clear: return isDay ? "sun.max.fill" : "moon.stars.fill"
        case .mainlyClear: return isDay ? "sun.min.fill" : "moon.fill"
        case .partlyCloudy: return isDay ? "cloud.sun.fill" : "cloud.moon.fill"
        case .overcast: return "cloud.fill"
        case .fog: return "cloud.fog.fill"
        case .drizzle: return "cloud.drizzle.fill"
        case .freezingDrizzle, .freezingRain: return "cloud.sleet.fill"
        case .rain: return "cloud.rain.fill"
        case .showers: return isDay ? "cloud.sun.rain.fill" : "cloud.moon.rain.fill"
        case .snow, .snowGrains: return "cloud.snow.fill"
        case .snowShowers: return "cloud.snow.fill"
        case .thunderstorm: return "cloud.bolt.rain.fill"
        case .thunderstormHail: return "cloud.hail.fill"
        }
    }
}
