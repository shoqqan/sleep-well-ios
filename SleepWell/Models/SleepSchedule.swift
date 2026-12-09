import Foundation

/// Bedtime and wake-up time as minutes from local midnight (23:00 = 1380).
struct SleepSchedule: Equatable {
    var bedtimeMinutes: Int
    var wakeMinutes: Int

    static let `default` = SleepSchedule(bedtimeMinutes: 23 * 60, wakeMinutes: 7 * 60)

    /// Length of the night, crossing midnight if needed (23:00 → 07:00 = 480).
    var durationMinutes: Int {
        let minutesPerDay = 24 * 60
        return (wakeMinutes - bedtimeMinutes + minutesPerDay) % minutesPerDay
    }
}
