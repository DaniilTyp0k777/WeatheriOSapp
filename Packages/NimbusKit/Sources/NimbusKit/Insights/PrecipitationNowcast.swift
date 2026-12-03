import Foundation

/// "Rain starts in N minutes" from Open-Meteo 15-minute data.
public enum PrecipitationNowcast: Equatable, Sendable {
    public enum Kind: String, Sendable { case rain, snow, mixed }

    case none
    /// Precipitation now; `endsInMinutes` is nil if it lasts beyond the data window.
    case ongoing(kind: Kind, endsInMinutes: Int?)
    case startsIn(minutes: Int, kind: Kind)

    /// mm per 15 min regarded as "it's actually raining".
    public static let threshold = 0.1

    public static func evaluate(_ points: [MinutelyPoint], now: Date = Date(), horizonMinutes: Int = 120) -> PrecipitationNowcast {
        let sorted = points.sorted { $0.time < $1.time }
        // The slot that contains "now" is the one starting up to 15 minutes before now.
        let window = sorted.filter {
            $0.time > now.addingTimeInterval(-15 * 60) && $0.time <= now.addingTimeInterval(Double(horizonMinutes) * 60)
        }
        guard let first = window.first else { return .none }

        func isWet(_ p: MinutelyPoint) -> Bool { p.precipitation >= threshold || p.snowfall * 10 >= threshold }
        func minutes(until date: Date) -> Int { max(0, Int((date.timeIntervalSince(now) / 60).rounded())) }
        func kind(of slice: [MinutelyPoint]) -> Kind {
            let rain = slice.reduce(0) { $0 + $1.rain }
            let snowWater = slice.reduce(0) { $0 + $1.snowfall * 10 / 7 } // ~cm snow → mm water
            if rain > 0 && snowWater > 0 { return snowWater > rain * 3 ? .snow : (rain > snowWater * 3 ? .rain : .mixed) }
            return snowWater > 0 ? .snow : .rain
        }

        if isWet(first) {
            let wet = Array(window.prefix { isWet($0) })
            if let dry = window.first(where: { !isWet($0) }) {
                return .ongoing(kind: kind(of: wet), endsInMinutes: minutes(until: dry.time))
            }
            return .ongoing(kind: kind(of: wet), endsInMinutes: nil)
        }
        if let startIndex = window.firstIndex(where: isWet) {
            let wet = Array(window[startIndex...].prefix { isWet($0) })
            return .startsIn(minutes: minutes(until: window[startIndex].time), kind: kind(of: wet))
        }
        return .none
    }
}
