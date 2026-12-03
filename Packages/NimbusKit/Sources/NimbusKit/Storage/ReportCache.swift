import Foundation

/// Disk cache of parsed weather reports, one JSON file per place.
public actor ReportCache {
    public struct Entry: Codable, Sendable {
        public var report: WeatherReport
        public var savedAt: Date
    }

    private let directory: URL
    private var memory: [String: Entry] = [:]

    public init(directory: URL? = nil) {
        if let directory {
            self.directory = directory
        } else {
            let base = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first
                ?? FileManager.default.temporaryDirectory
            self.directory = base.appendingPathComponent("NimbusReports", isDirectory: true)
        }
        try? FileManager.default.createDirectory(at: self.directory, withIntermediateDirectories: true)
    }

    private func fileURL(for key: String) -> URL {
        let safe = key.replacingOccurrences(of: "/", with: "_")
        return directory.appendingPathComponent("\(safe).json")
    }

    public func store(_ report: WeatherReport, for key: String, at date: Date = Date()) {
        let entry = Entry(report: report, savedAt: date)
        memory[key] = entry
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .secondsSince1970
        if let data = try? encoder.encode(entry) {
            try? data.write(to: fileURL(for: key), options: .atomic)
        }
    }

    public func entry(for key: String) -> Entry? {
        if let e = memory[key] { return e }
        guard let data = try? Data(contentsOf: fileURL(for: key)) else { return nil }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .secondsSince1970
        guard let e = try? decoder.decode(Entry.self, from: data) else { return nil }
        memory[key] = e
        return e
    }

    public func remove(for key: String) {
        memory[key] = nil
        try? FileManager.default.removeItem(at: fileURL(for: key))
    }
}
