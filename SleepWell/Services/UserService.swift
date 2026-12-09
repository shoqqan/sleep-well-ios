import Foundation

struct UserService {
    private let client: APIClient

    init(client: APIClient = URLSessionAPIClient.shared) {
        self.client = client
    }

    func fetchMe(completion: @escaping (Result<User, APIError>) -> Void) {
        client.send(.me, completion: completion)
    }

    func update(_ request: UpdateMeRequest, completion: @escaping (Result<User, APIError>) -> Void) {
        client.send(.updateMe(request), completion: completion)
    }

    func updateSchedule(
        _ schedule: SleepSchedule,
        completion: @escaping (Result<User, APIError>) -> Void
    ) {
        var request = UpdateMeRequest()
        request.bedtimeMinutes = schedule.bedtimeMinutes
        request.wakeMinutes = schedule.wakeMinutes
        request.sleepGoalMinutes = schedule.durationMinutes
        update(request, completion: completion)
    }
}
