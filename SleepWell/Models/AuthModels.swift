import Foundation

struct AuthResponse: Decodable {
    let accessToken: String
    let user: User

    enum CodingKeys: String, CodingKey {
        case user
        case accessToken = "access_token"
    }
}

struct RegisterRequest: Encodable {
    let email: String
    let password: String
    let name: String
    let timezone: String
}

struct LoginRequest: Encodable {
    let email: String
    let password: String
}

/// PATCH /me — only the fields that are set are sent.
struct UpdateMeRequest: Encodable {
    var birthYear: Int?
    var sleepGoalMinutes: Int?
    var bedtimeMinutes: Int?
    var wakeMinutes: Int?
    var timezone: String?
    var onboarded: Bool?

    enum CodingKeys: String, CodingKey {
        case timezone, onboarded
        case birthYear = "birth_year"
        case sleepGoalMinutes = "sleep_goal_minutes"
        case bedtimeMinutes = "bedtime_minutes"
        case wakeMinutes = "wake_minutes"
    }
}
