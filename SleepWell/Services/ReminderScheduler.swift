import Foundation
import UserNotifications

/// Schedules a daily "time to wind down" notification 30 minutes before bedtime.
struct ReminderScheduler {
    private static let identifier = "bedtime-reminder"
    private static let enabledKey = "bedtimeReminderEnabled"
    private static let leadMinutes = 30

    private let center: UNUserNotificationCenter
    private let defaults: UserDefaults

    init(center: UNUserNotificationCenter = .current(), defaults: UserDefaults = .standard) {
        self.center = center
        self.defaults = defaults
    }

    var isEnabled: Bool {
        defaults.bool(forKey: Self.enabledKey)
    }

    /// Asks for permission if needed; calls back on the main queue with the final state.
    func enable(bedtimeMinutes: Int, completion: @escaping (Bool) -> Void) {
        center.requestAuthorization(options: [.alert, .sound]) { granted, _ in
            DispatchQueue.main.async {
                defaults.set(granted, forKey: Self.enabledKey)
                if granted {
                    schedule(bedtimeMinutes: bedtimeMinutes)
                }
                completion(granted)
            }
        }
    }

    func disable() {
        defaults.set(false, forKey: Self.enabledKey)
        center.removePendingNotificationRequests(withIdentifiers: [Self.identifier])
    }

    /// Re-schedules with a new bedtime if reminders are on.
    func reschedule(bedtimeMinutes: Int) {
        guard isEnabled else { return }
        schedule(bedtimeMinutes: bedtimeMinutes)
    }

    // MARK: - Private

    private func schedule(bedtimeMinutes: Int) {
        let minutesPerDay = 24 * 60
        let fireAt = (bedtimeMinutes - Self.leadMinutes + minutesPerDay) % minutesPerDay

        let content = UNMutableNotificationContent()
        content.title = "Time to wind down"
        content.body = "Bedtime is in \(Self.leadMinutes) minutes. Your sky is waiting."
        content.sound = .default

        var components = DateComponents()
        components.hour = fireAt / 60
        components.minute = fireAt % 60
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)

        center.removePendingNotificationRequests(withIdentifiers: [Self.identifier])
        center.add(UNNotificationRequest(identifier: Self.identifier, content: content, trigger: trigger))
    }
}
