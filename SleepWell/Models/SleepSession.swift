import Foundation

enum SleepStage: String, Decodable {
    case bright = "BRIGHT"
    case dim = "DIM"
    case tooEarly = "TOO_EARLY"

    var title: String {
        switch self {
        case .bright: return "Bright"
        case .dim: return "Dim"
        case .tooEarly: return "Too early"
        }
    }
}

struct SleepSession: Decodable, Equatable {
    let id: String
    let startedAt: Date
    let endedAt: Date?
    let durationMinutes: Int?
    /// "2026-10-25": the night this sleep belongs to.
    let nightDate: String?
    let stage: SleepStage?
    let coinsEarned: Int
    let skyItem: SkyItemSummary?

    enum CodingKeys: String, CodingKey {
        case id, stage
        case startedAt = "started_at"
        case endedAt = "ended_at"
        case durationMinutes = "duration_minutes"
        case nightDate = "night_date"
        case coinsEarned = "coins_earned"
        case skyItem = "sky_item"
    }

    /// "7h 55m", or the time slept so far while the session is running.
    var durationText: String {
        let minutes = durationMinutes ?? Int(Date().timeIntervalSince(startedAt) / 60)
        return TimeFormatter.duration(minutes: minutes)
    }

    /// "23:10 – 07:05"
    var timeRangeText: String {
        let start = TimeFormatter.clock(startedAt)
        guard let endedAt else { return start }
        return "\(start) – \(TimeFormatter.clock(endedAt))"
    }

    var night: Date? {
        nightDate.flatMap(TimeFormatter.parseDay)
    }
}

/// `/sleep/current` answers `{ "session": null }` when the user is awake.
struct CurrentSleep: Decodable {
    let session: SleepSession?
}
