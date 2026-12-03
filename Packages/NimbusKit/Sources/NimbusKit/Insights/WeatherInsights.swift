import Foundation

/// Plain-language facts about the weather. The app turns them into localized sentences.
public enum WeatherInsight: Equatable, Sendable {
    public enum FeelsReason: String, Sendable { case wind, humidity, sun, dryAir }

    case precipitation(PrecipitationNowcast)
    case feelsColder(degrees: Double, reason: FeelsReason)
    case feelsWarmer(degrees: Double, reason: FeelsReason)
    case strongGusts(kmh: Double)
    case highUV(index: Double)
    case poorAirQuality(level: AirQuality.Level)
    case lowVisibility(meters: Double)
    case frostTonight(minimum: Double)
    case tomorrowWarmer(degrees: Double)
    case tomorrowColder(degrees: Double)
    case rainLaterToday(probability: Double, hour: Date)
    case snowLaterToday(probability: Double, hour: Date)
}

public enum WeatherInsights {
    /// Ordered by importance: most relevant first.
    public static func make(for report: WeatherReport, now: Date = Date()) -> [WeatherInsight] {
        var result: [WeatherInsight] = []
        let c = report.current

        let nowcast = PrecipitationNowcast.evaluate(report.minutely, now: now)
        if nowcast != .none { result.append(.precipitation(nowcast)) }

        if let feels = c.apparentTemperature {
            let delta = feels - c.temperature
            if delta <= -3 {
                let reason: WeatherInsight.FeelsReason = (c.windSpeed ?? 0) >= 15 ? .wind : .humidity
                result.append(.feelsColder(degrees: -delta, reason: reason))
            } else if delta >= 3 {
                let reason: WeatherInsight.FeelsReason = (c.humidity ?? 0) >= 60 ? .humidity : .sun
                result.append(.feelsWarmer(degrees: delta, reason: reason))
            }
        }

        if let gusts = c.windGusts, gusts >= 50 { result.append(.strongGusts(kmh: gusts)) }

        if let level = report.airQuality?.level, level.rawValue >= AirQuality.Level.poor.rawValue {
            result.append(.poorAirQuality(level: level))
        }

        if let vis = c.visibility, vis < 1_000 { result.append(.lowVisibility(meters: vis)) }

        let uvToday = max(c.uvIndex ?? 0, report.today?.uvIndexMax ?? 0)
        if c.isDay, uvToday >= 6 { result.append(.highUV(index: uvToday)) }

        // Later today (if not already raining/snowing within nowcast).
        if case .none = nowcast {
            let calendar = Self.calendar(for: report)
            let laterToday = report.hourly.filter {
                $0.time > now && calendar.isDate($0.time, inSameDayAs: now)
            }
            if let wet = laterToday.first(where: { ($0.precipitationProbability ?? 0) >= 50 && ($0.precipitation ?? 0) >= 0.2 }) {
                let p = wet.precipitationProbability ?? 0
                if (wet.snowfall ?? 0) > 0 && (wet.rain ?? 0) == 0 {
                    result.append(.snowLaterToday(probability: p, hour: wet.time))
                } else {
                    result.append(.rainLaterToday(probability: p, hour: wet.time))
                }
            }
        }

        if report.daily.count >= 2 {
            let today = report.daily[0], tomorrow = report.daily[1]
            if tomorrow.temperatureMin <= 0 && today.temperatureMin > 0 && c.temperature > 0 {
                result.append(.frostTonight(minimum: tomorrow.temperatureMin))
            }
            let diff = tomorrow.temperatureMax - today.temperatureMax
            if diff >= 5 { result.append(.tomorrowWarmer(degrees: diff)) }
            if diff <= -5 { result.append(.tomorrowColder(degrees: -diff)) }
        }
        return result
    }

    static func calendar(for report: WeatherReport) -> Calendar {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = report.timeZone
        return cal
    }
}
