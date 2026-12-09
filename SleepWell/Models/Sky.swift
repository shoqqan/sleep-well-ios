import Foundation

// MARK: - Range

enum SkyRange: String, CaseIterable {
    case week
    case month

    var title: String {
        switch self {
        case .week: return "Week"
        case .month: return "Month"
        }
    }
}

// MARK: - Responses

struct SkyStats: Decodable, Equatable {
    let nights: Int
    let bright: Int
    let coinsEarned: Int

    enum CodingKeys: String, CodingKey {
        case nights, bright
        case coinsEarned = "coins_earned"
    }
}

struct SkyResponse: Decodable, Equatable {
    let rangeStart: String
    let rangeEnd: String
    let nights: [SleepSession]
    let stats: SkyStats

    enum CodingKeys: String, CodingKey {
        case nights, stats
        case rangeStart = "range_start"
        case rangeEnd = "range_end"
    }

    /// "Oct 19 – 25"
    var periodText: String {
        TimeFormatter.period(from: rangeStart, to: rangeEnd)
    }
}

/// `/sky/nights/:id`: all fields of a session plus a few extras.
struct SkyNightDetail: Decodable, Equatable {
    let session: SleepSession
    let goalMinutes: Int
    let skyItemDescription: String?

    enum CodingKeys: String, CodingKey {
        case goalMinutes = "goal_minutes"
        case skyItemDescription = "sky_item_description"
    }

    init(from decoder: Decoder) throws {
        // The session fields sit at the same level as the extras.
        session = try SleepSession(from: decoder)
        let container = try decoder.container(keyedBy: CodingKeys.self)
        goalMinutes = try container.decode(Int.self, forKey: .goalMinutes)
        skyItemDescription = try container.decodeIfPresent(String.self, forKey: .skyItemDescription)
    }
}
