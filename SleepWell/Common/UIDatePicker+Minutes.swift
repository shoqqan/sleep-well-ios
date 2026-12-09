import UIKit

extension UIDatePicker {
    /// The picked time as minutes from midnight (23:30 → 1410).
    var minutesFromMidnight: Int {
        let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
        return (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
    }

    func setMinutesFromMidnight(_ minutes: Int) {
        let today = Calendar.current.startOfDay(for: Date())
        date = Calendar.current.date(byAdding: .minute, value: minutes, to: today) ?? today
    }
}

extension SleepSchedule {
    /// Reads a schedule from a bedtime picker and a wake-up picker.
    init(bedtime: UIDatePicker, wake: UIDatePicker) {
        self.init(bedtimeMinutes: bedtime.minutesFromMidnight, wakeMinutes: wake.minutesFromMidnight)
    }

    /// "8h of sleep"
    var durationText: String {
        "\(TimeFormatter.duration(minutes: durationMinutes)) of sleep"
    }
}
