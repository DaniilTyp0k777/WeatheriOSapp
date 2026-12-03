import Foundation

public enum TemperatureUnit: String, CaseIterable, Codable, Sendable {
    case celsius, fahrenheit
}

public enum WindSpeedUnit: String, CaseIterable, Codable, Sendable {
    case kilometersPerHour, metersPerSecond, milesPerHour
}

public enum PrecipitationUnit: String, CaseIterable, Codable, Sendable {
    case millimeters, inches
}

public enum PressureUnit: String, CaseIterable, Codable, Sendable {
    case hectopascals, millimetersOfMercury
}

public struct UnitPreferences: Codable, Equatable, Sendable {
    public var temperature: TemperatureUnit
    public var windSpeed: WindSpeedUnit
    public var precipitation: PrecipitationUnit
    public var pressure: PressureUnit

    public init(
        temperature: TemperatureUnit = .celsius,
        windSpeed: WindSpeedUnit = .metersPerSecond,
        precipitation: PrecipitationUnit = .millimeters,
        pressure: PressureUnit = .millimetersOfMercury
    ) {
        self.temperature = temperature
        self.windSpeed = windSpeed
        self.precipitation = precipitation
        self.pressure = pressure
    }

    public static let `default` = UnitPreferences()
}

/// All raw data is stored in metric base units (°C, km/h, mm, hPa, m) and converted on display.
public enum UnitConverter {
    public static func temperature(_ celsius: Double, to unit: TemperatureUnit) -> Double {
        switch unit {
        case .celsius: return celsius
        case .fahrenheit: return celsius * 9 / 5 + 32
        }
    }

    /// Converts a temperature *difference* (no offset).
    public static func temperatureDelta(_ celsius: Double, to unit: TemperatureUnit) -> Double {
        switch unit {
        case .celsius: return celsius
        case .fahrenheit: return celsius * 9 / 5
        }
    }

    public static func windSpeed(_ kmh: Double, to unit: WindSpeedUnit) -> Double {
        switch unit {
        case .kilometersPerHour: return kmh
        case .metersPerSecond: return kmh / 3.6
        case .milesPerHour: return kmh / 1.609344
        }
    }

    public static func precipitation(_ mm: Double, to unit: PrecipitationUnit) -> Double {
        switch unit {
        case .millimeters: return mm
        case .inches: return mm / 25.4
        }
    }

    /// Open-Meteo reports snowfall in centimeters of fresh snow.
    public static func snowfall(_ cm: Double, to unit: PrecipitationUnit) -> Double {
        switch unit {
        case .millimeters: return cm * 10
        case .inches: return cm / 2.54
        }
    }

    public static func pressure(_ hPa: Double, to unit: PressureUnit) -> Double {
        switch unit {
        case .hectopascals: return hPa
        case .millimetersOfMercury: return hPa * 0.750061683
        }
    }

    /// Compass point index 0...15 (N, NNE, NE, ... NNW) for a meteorological direction in degrees.
    public static func compassIndex(degrees: Double) -> Int {
        let normalized = (degrees.truncatingRemainder(dividingBy: 360) + 360).truncatingRemainder(dividingBy: 360)
        return Int((normalized / 22.5).rounded()) % 16
    }

    /// Beaufort scale 0...12 for a wind speed in km/h.
    public static func beaufort(kmh: Double) -> Int {
        let limits: [Double] = [1, 6, 12, 20, 29, 39, 50, 62, 75, 89, 103, 118]
        return limits.firstIndex(where: { kmh < $0 }) ?? 12
    }
}
