import Foundation

/// A saved or searchable location.
public struct Place: Identifiable, Codable, Hashable, Sendable {
    public enum Source: String, Codable, Sendable {
        case openMeteo, mapKit, manual, currentLocation
    }

    public var id: String
    public var name: String
    /// Region / district, e.g. "Одесская область".
    public var region: String?
    public var country: String?
    public var countryCode: String?
    public var latitude: Double
    public var longitude: Double
    public var timeZoneIdentifier: String?
    public var source: Source

    public init(
        id: String = UUID().uuidString,
        name: String,
        region: String? = nil,
        country: String? = nil,
        countryCode: String? = nil,
        latitude: Double,
        longitude: Double,
        timeZoneIdentifier: String? = nil,
        source: Source
    ) {
        self.id = id
        self.name = name
        self.region = region
        self.country = country
        self.countryCode = countryCode
        self.latitude = latitude
        self.longitude = longitude
        self.timeZoneIdentifier = timeZoneIdentifier
        self.source = source
    }

    /// "Region, Country" without empty parts or duplicates of the name.
    public var subtitle: String {
        [region, country]
            .compactMap { $0 }
            .filter { !$0.isEmpty && $0 != name }
            .joined(separator: ", ")
    }

    /// Stable key for caching (coordinates rounded to ~1 km).
    public var cacheKey: String {
        String(format: "%.2f_%.2f", latitude, longitude)
    }

    /// Validates manually entered coordinates.
    public static func isValid(latitude: Double, longitude: Double) -> Bool {
        (-90...90).contains(latitude) && (-180...180).contains(longitude)
            && latitude.isFinite && longitude.isFinite
    }

    /// Parses a string like "46.48, 30.72" or "46,48 30,72".
    public static func parseCoordinates(_ text: String) -> (latitude: Double, longitude: Double)? {
        let separators = CharacterSet(charactersIn: " ;\t\n")
        var parts = text
            .components(separatedBy: separators)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        if parts.count == 1 {
            // "46.48,30.72"
            parts = parts[0].components(separatedBy: ",")
        }
        if parts.count == 2 {
            // Trim separator commas first ("46.48," → "46.48"), then treat decimal commas as dots.
            let cleaned = parts.map {
                $0.trimmingCharacters(in: CharacterSet(charactersIn: ","))
                    .replacingOccurrences(of: ",", with: ".")
            }
            if let lat = Double(cleaned[0]), let lon = Double(cleaned[1]), isValid(latitude: lat, longitude: lon) {
                return (lat, lon)
            }
        }
        if parts.count == 4 {
            // "46,48, 30,72" split into four pieces
            if let lat = Double(parts[0] + "." + parts[1]), let lon = Double(parts[2] + "." + parts[3]),
               isValid(latitude: lat, longitude: lon) {
                return (lat, lon)
            }
        }
        return nil
    }
}
