import Foundation

/// All the date/time strings the app shows, in one place.
enum TimeFormatter {

    /// 475 → "7h 55m", 480 → "8h", 40 → "40m"
    static func duration(minutes: Int) -> String {
        let hours = max(minutes, 0) / 60
        let rest = max(minutes, 0) % 60
        switch (hours, rest) {
        case (0, _): return "\(rest)m"
        case (_, 0): return "\(hours)h"
        default: return "\(hours)h \(rest)m"
        }
    }

    /// 1380 → "23:00"
    static func clock(minutesFromMidnight minutes: Int) -> String {
        String(format: "%02d:%02d", minutes / 60 % 24, minutes % 60)
    }

    /// Date → "23:10" in the device time zone.
    static func clock(_ date: Date) -> String {
        date.formatted(.dateTime.hour(.twoDigits(amPM: .omitted)).minute(.twoDigits))
    }

    /// "2026-10-25" → Date at UTC midnight.
    static func parseDay(_ value: String) -> Date? {
        dayFormatter.date(from: value)
    }

    /// "2026-10-25" → "Sunday, Oct 25"
    static func nightTitle(_ value: String) -> String {
        guard let date = parseDay(value) else { return value }
        return utcFormatted(date, "EEEE, MMM d")
    }

    /// "2026-10-25" → "Sun 25"
    static func shortNight(_ value: String) -> String {
        guard let date = parseDay(value) else { return value }
        return utcFormatted(date, "EEE d")
    }

    /// "2026-10-19", "2026-10-25" → "Oct 19 – 25"
    static func period(from start: String, to end: String) -> String {
        guard let startDate = parseDay(start), let endDate = parseDay(end) else {
            return "\(start) – \(end)"
        }
        let sameMonth = utcFormatted(startDate, "MM") == utcFormatted(endDate, "MM")
        return "\(utcFormatted(startDate, "MMM d")) – \(utcFormatted(endDate, sameMonth ? "d" : "MMM d"))"
    }

    // MARK: - Private

    private static let utc = TimeZone(identifier: "UTC") ?? .current

    private static let dayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = utc
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    private static func utcFormatted(_ date: Date, _ format: String) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US")
        formatter.timeZone = utc
        formatter.dateFormat = format
        return formatter.string(from: date)
    }
}
