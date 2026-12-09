import Foundation

/// Collected step by step during onboarding and passed forward between screens.
struct OnboardingAnswers {
    var birthYear = 2000
    var usualSleep: UsualSleep = .sevenToEight

    /// Answer to "How much sleep do you usually get at night?"
    enum UsualSleep: Int, CaseIterable {
        case lessThanSix
        case sixToSeven
        case sevenToEight
        case moreThanEight

        var title: String {
            switch self {
            case .lessThanSix: return "Less than 6 hours"
            case .sixToSeven: return "6 – 7 hours"
            case .sevenToEight: return "7 – 8 hours"
            case .moreThanEight: return "More than 8 hours"
            }
        }

        /// A realistic first goal: a bit more than the user sleeps today.
        var suggestedGoalMinutes: Int {
            switch self {
            case .lessThanSix: return 7 * 60
            case .sixToSeven: return 7 * 60 + 30
            case .sevenToEight: return 8 * 60
            case .moreThanEight: return 8 * 60 + 30
            }
        }
    }

    /// Wake up at 07:00 and go to bed early enough to reach the goal.
    var suggestedSchedule: SleepSchedule {
        let wake = SleepSchedule.default.wakeMinutes
        let minutesPerDay = 24 * 60
        let bedtime = (wake - usualSleep.suggestedGoalMinutes + minutesPerDay) % minutesPerDay
        return SleepSchedule(bedtimeMinutes: bedtime, wakeMinutes: wake)
    }
}
