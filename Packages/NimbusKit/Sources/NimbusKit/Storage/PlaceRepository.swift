import Foundation

/// Persists the ordered list of saved places as JSON.
public struct PlaceRepository: Sendable {
    private let fileURL: URL

    public init(fileURL: URL? = nil) {
        if let fileURL {
            self.fileURL = fileURL
        } else {
            let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
                ?? FileManager.default.temporaryDirectory
            try? FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
            self.fileURL = base.appendingPathComponent("places.json")
        }
    }

    public func load() -> [Place] {
        guard let data = try? Data(contentsOf: fileURL),
              let places = try? JSONDecoder().decode([Place].self, from: data) else { return [] }
        return places
    }

    public func save(_ places: [Place]) throws {
        let data = try JSONEncoder().encode(places)
        try data.write(to: fileURL, options: .atomic)
    }
}

public extension Array where Element == Place {
    /// Adds a place unless one already exists within ~1 km. Returns the index of the place.
    @discardableResult
    mutating func addUnique(_ place: Place) -> Int {
        if let i = firstIndex(where: { abs($0.latitude - place.latitude) < 0.01 && abs($0.longitude - place.longitude) < 0.01 }) {
            return i
        }
        append(place)
        return count - 1
    }
}
