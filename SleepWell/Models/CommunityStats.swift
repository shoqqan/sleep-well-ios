import Foundation

struct CommunityStats: Decodable, Equatable {
    let totalSleepHours: Int
    let dreamers: Int

    enum CodingKeys: String, CodingKey {
        case dreamers
        case totalSleepHours = "total_sleep_hours"
    }
}
