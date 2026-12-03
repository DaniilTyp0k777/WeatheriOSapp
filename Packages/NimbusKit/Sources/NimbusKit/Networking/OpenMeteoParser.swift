import Foundation

/// Converts raw Open-Meteo JSON into domain models.
public enum OpenMeteoParser {
    public static func forecast(from data: Data, fetchedAt: Date = Date()) throws -> WeatherReport {
        let dto: OMForecastResponse
        do {
            dto = try JSONDecoder().decode(OMForecastResponse.self, from: data)
        } catch {
            throw NimbusError.decoding(String(describing: error))
        }
        let tz = TimeZone(identifier: dto.timezone) ?? TimeZone(secondsFromGMT: dto.utc_offset_seconds) ?? .gmt
        let parser = LocalDateParser(timeZone: tz)

        guard let cur = dto.current, let curTime = parser.dateTime(cur.time), let temp = cur["temperature_2m"] else {
            throw NimbusError.decoding("missing current conditions")
        }
        let current = CurrentConditions(
            time: curTime,
            temperature: temp,
            apparentTemperature: cur["apparent_temperature"],
            humidity: cur["relative_humidity_2m"],
            dewPoint: cur["dew_point_2m"],
            pressure: cur["pressure_msl"],
            windSpeed: cur["wind_speed_10m"],
            windGusts: cur["wind_gusts_10m"],
            windDirection: cur["wind_direction_10m"],
            cloudCover: cur["cloud_cover"],
            visibility: cur["visibility"],
            uvIndex: cur["uv_index"],
            precipitation: cur["precipitation"],
            rain: sumOptional(cur["rain"], cur["showers"]),
            snowfall: cur["snowfall"],
            weatherCode: Int(cur["weather_code"] ?? 0),
            isDay: (cur["is_day"] ?? 1) >= 1
        )

        var hourly: [HourlyPoint] = []
        if let h = dto.hourly {
            for (i, t) in h.time.enumerated() {
                guard let date = parser.dateTime(t), let temp = h.number("temperature_2m", i) else { continue }
                hourly.append(HourlyPoint(
                    time: date,
                    temperature: temp,
                    apparentTemperature: h.number("apparent_temperature", i),
                    precipitationProbability: h.number("precipitation_probability", i),
                    precipitation: h.number("precipitation", i),
                    rain: h.sum("rain", "showers", i),
                    snowfall: h.number("snowfall", i),
                    weatherCode: Int(h.number("weather_code", i) ?? 0),
                    windSpeed: h.number("wind_speed_10m", i),
                    windGusts: h.number("wind_gusts_10m", i),
                    windDirection: h.number("wind_direction_10m", i),
                    uvIndex: h.number("uv_index", i),
                    cloudCover: h.number("cloud_cover", i),
                    humidity: h.number("relative_humidity_2m", i),
                    isDay: (h.number("is_day", i) ?? 1) >= 1
                ))
            }
        }

        var daily: [DailyPoint] = []
        if let d = dto.daily {
            for (i, t) in d.time.enumerated() {
                guard let date = parser.date(t),
                      let max = d.number("temperature_2m_max", i),
                      let min = d.number("temperature_2m_min", i) else { continue }
                daily.append(DailyPoint(
                    date: date,
                    weatherCode: Int(d.number("weather_code", i) ?? 0),
                    temperatureMax: max,
                    temperatureMin: min,
                    apparentTemperatureMax: d.number("apparent_temperature_max", i),
                    apparentTemperatureMin: d.number("apparent_temperature_min", i),
                    sunrise: d.string("sunrise", i).flatMap(parser.dateTime),
                    sunset: d.string("sunset", i).flatMap(parser.dateTime),
                    uvIndexMax: d.number("uv_index_max", i),
                    precipitationSum: d.number("precipitation_sum", i),
                    rainSum: d.sum("rain_sum", "showers_sum", i),
                    snowfallSum: d.number("snowfall_sum", i),
                    precipitationProbabilityMax: d.number("precipitation_probability_max", i),
                    windSpeedMax: d.number("wind_speed_10m_max", i),
                    windGustsMax: d.number("wind_gusts_10m_max", i),
                    windDirectionDominant: d.number("wind_direction_10m_dominant", i)
                ))
            }
        }

        var minutely: [MinutelyPoint] = []
        if let m = dto.minutely_15 {
            for (i, t) in m.time.enumerated() {
                guard let date = parser.dateTime(t) else { continue }
                minutely.append(MinutelyPoint(
                    time: date,
                    precipitation: m.number("precipitation", i) ?? 0,
                    rain: m.number("rain", i) ?? 0,
                    snowfall: m.number("snowfall", i) ?? 0
                ))
            }
        }

        return WeatherReport(
            latitude: dto.latitude,
            longitude: dto.longitude,
            timeZoneIdentifier: tz.identifier,
            utcOffsetSeconds: dto.utc_offset_seconds,
            fetchedAt: fetchedAt,
            current: current,
            hourly: hourly,
            daily: daily,
            minutely: minutely
        )
    }

    public static func airQuality(from data: Data) throws -> AirQuality? {
        let dto = try JSONDecoder().decode(OMAirQualityResponse.self, from: data)
        guard let c = dto.current else { return nil }
        return AirQuality(
            europeanAQI: c["european_aqi"],
            usAQI: c["us_aqi"],
            pm2_5: c["pm2_5"],
            pm10: c["pm10"],
            ozone: c["ozone"],
            nitrogenDioxide: c["nitrogen_dioxide"]
        )
    }

    public static func places(from data: Data) throws -> [Place] {
        let dto = try JSONDecoder().decode(OMGeocodingResponse.self, from: data)
        return (dto.results ?? []).map { r in
            Place(
                id: "om-\(r.id)",
                name: r.name,
                region: r.admin1 ?? r.admin2,
                country: r.country,
                countryCode: r.country_code,
                latitude: r.latitude,
                longitude: r.longitude,
                timeZoneIdentifier: r.timezone,
                source: .openMeteo
            )
        }
    }

    private static func sumOptional(_ a: Double?, _ b: Double?) -> Double? {
        if a == nil && b == nil { return nil }
        return (a ?? 0) + (b ?? 0)
    }
}

/// Parses Open-Meteo local ISO times ("2026-12-03T14:00", "2026-12-03") in the location's time zone.
struct LocalDateParser {
    private let dateTimeFormatter: DateFormatter
    private let dateFormatter: DateFormatter

    init(timeZone: TimeZone) {
        dateTimeFormatter = DateFormatter()
        dateTimeFormatter.locale = Locale(identifier: "en_US_POSIX")
        dateTimeFormatter.calendar = Calendar(identifier: .gregorian)
        dateTimeFormatter.timeZone = timeZone
        dateTimeFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm"

        dateFormatter = DateFormatter()
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        dateFormatter.calendar = Calendar(identifier: .gregorian)
        dateFormatter.timeZone = timeZone
        dateFormatter.dateFormat = "yyyy-MM-dd"
    }

    func dateTime(_ s: String) -> Date? { dateTimeFormatter.date(from: s) }
    func date(_ s: String) -> Date? { dateFormatter.date(from: s) }
}
