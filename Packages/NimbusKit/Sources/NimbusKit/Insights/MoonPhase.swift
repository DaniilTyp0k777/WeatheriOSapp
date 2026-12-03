import Foundation

/// Approximate moon phase (accurate to a few hours), computed locally — no network needed.
public struct MoonPhase: Equatable, Sendable {
    public enum Name: String, Sendable, CaseIterable {
        case newMoon, waxingCrescent, firstQuarter, waxingGibbous
        case fullMoon, waningGibbous, lastQuarter, waningCrescent
    }

    /// 0 = new moon, 0.5 = full moon, → 1 = next new moon.
    public let fraction: Double
    /// Illuminated share of the disc, 0...1.
    public let illumination: Double

    static let synodicMonth = 29.530588853
    /// Reference new moon: 2000-01-06 18:14 UTC.
    static let referenceNewMoon = Date(timeIntervalSince1970: 947_182_440)

    public init(date: Date) {
        let days = date.timeIntervalSince(Self.referenceNewMoon) / 86_400
        var f = (days / Self.synodicMonth).truncatingRemainder(dividingBy: 1)
        if f < 0 { f += 1 }
        fraction = f
        illumination = (1 - cos(2 * .pi * f)) / 2
    }

    /// Age of the moon in days since new moon.
    public var ageInDays: Double { fraction * Self.synodicMonth }

    public var name: Name {
        switch fraction {
        case ..<0.0339, 0.9661...: return .newMoon
        case ..<0.2161: return .waxingCrescent
        case ..<0.2839: return .firstQuarter
        case ..<0.4661: return .waxingGibbous
        case ..<0.5339: return .fullMoon
        case ..<0.7161: return .waningGibbous
        case ..<0.7839: return .lastQuarter
        default: return .waningCrescent
        }
    }

    public var symbolName: String {
        switch name {
        case .newMoon: return "moonphase.new.moon"
        case .waxingCrescent: return "moonphase.waxing.crescent"
        case .firstQuarter: return "moonphase.first.quarter"
        case .waxingGibbous: return "moonphase.waxing.gibbous"
        case .fullMoon: return "moonphase.full.moon"
        case .waningGibbous: return "moonphase.waning.gibbous"
        case .lastQuarter: return "moonphase.last.quarter"
        case .waningCrescent: return "moonphase.waning.crescent"
        }
    }
}
