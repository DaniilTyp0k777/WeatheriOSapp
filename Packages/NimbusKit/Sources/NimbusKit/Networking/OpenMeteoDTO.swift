import Foundation

struct DynamicKey: CodingKey {
    var stringValue: String
    var intValue: Int? { nil }
    init(stringValue: String) { self.stringValue = stringValue }
    init?(intValue: Int) { nil }
}

/// A block like `current`: `time` (ISO string) + numeric values.
struct OMValues: Decodable {
    var time: String
    var values: [String: Double]

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: DynamicKey.self)
        time = try c.decode(String.self, forKey: DynamicKey(stringValue: "time"))
        var v: [String: Double] = [:]
        for key in c.allKeys where key.stringValue != "time" {
            if let d = try? c.decodeIfPresent(Double.self, forKey: key) { v[key.stringValue] = d }
        }
        values = v
    }

    subscript(_ key: String) -> Double? { values[key] }
}

/// A block like `hourly`: `time` array of ISO strings + numeric arrays (null allowed).
/// `sunrise`/`sunset` in `daily` are string arrays too.
struct OMSeries: Decodable {
    var time: [String]
    var numbers: [String: [Double?]]
    var strings: [String: [String?]]

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: DynamicKey.self)
        time = try c.decode([String].self, forKey: DynamicKey(stringValue: "time"))
        var n: [String: [Double?]] = [:]
        var s: [String: [String?]] = [:]
        for key in c.allKeys where key.stringValue != "time" {
            if let d = try? c.decode([Double?].self, forKey: key) {
                n[key.stringValue] = d
            } else if let str = try? c.decode([String?].self, forKey: key) {
                s[key.stringValue] = str
            }
        }
        numbers = n
        strings = s
    }

    func number(_ key: String, _ i: Int) -> Double? {
        guard let arr = numbers[key], i < arr.count else { return nil }
        return arr[i]
    }

    func string(_ key: String, _ i: Int) -> String? {
        guard let arr = strings[key], i < arr.count else { return nil }
        return arr[i]
    }

    /// Sum of two optional series values, nil only if both are nil.
    func sum(_ a: String, _ b: String, _ i: Int) -> Double? {
        let x = number(a, i), y = number(b, i)
        if x == nil && y == nil { return nil }
        return (x ?? 0) + (y ?? 0)
    }
}

struct OMForecastResponse: Decodable {
    var latitude: Double
    var longitude: Double
    var timezone: String
    var utc_offset_seconds: Int
    var current: OMValues?
    var hourly: OMSeries?
    var daily: OMSeries?
    var minutely_15: OMSeries?
}

struct OMAirQualityResponse: Decodable {
    var current: OMValues?
}

struct OMGeocodingResponse: Decodable {
    struct Result: Decodable {
        var id: Int
        var name: String
        var latitude: Double
        var longitude: Double
        var country: String?
        var country_code: String?
        var admin1: String?
        var admin2: String?
        var timezone: String?
        var feature_code: String?
        var population: Int?
    }
    var results: [Result]?
}
