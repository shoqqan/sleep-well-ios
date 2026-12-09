import Foundation

struct User: Decodable, Equatable {
    let id: String
    let email: String
    let name: String
    let birthYear: Int?
    let sleepGoalMinutes: Int
    let bedtimeMinutes: Int
    let wakeMinutes: Int
    let timezone: String
    let coins: Int
    let currentStreak: Int
    let bestStreak: Int
    let totalSleepMinutes: Int
    let activeSkyItem: SkyItemSummary?
    let onboarded: Bool
    let createdAt: Date

    enum CodingKeys: String, CodingKey {
        case id, email, name, timezone, coins, onboarded
        case birthYear = "birth_year"
        case sleepGoalMinutes = "sleep_goal_minutes"
        case bedtimeMinutes = "bedtime_minutes"
        case wakeMinutes = "wake_minutes"
        case currentStreak = "current_streak"
        case bestStreak = "best_streak"
        case totalSleepMinutes = "total_sleep_minutes"
        case activeSkyItem = "active_sky_item"
        case createdAt = "created_at"
    }

    var schedule: SleepSchedule {
        SleepSchedule(bedtimeMinutes: bedtimeMinutes, wakeMinutes: wakeMinutes)
    }

    /// "KD" for "Kamila Demo" — shown in the profile avatar.
    var initials: String {
        let letters = name.split(separator: " ").prefix(2).compactMap(\.first)
        return letters.isEmpty ? "?" : String(letters).uppercased()
    }
}
