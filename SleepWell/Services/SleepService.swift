import Foundation

struct SleepService {
    /// Sessions shorter than this earn nothing (matches the backend rule).
    static let minimumSleepMinutes = 3 * 60

    private let client: APIClient

    init(client: APIClient = URLSessionAPIClient.shared) {
        self.client = client
    }

    func current(completion: @escaping (Result<SleepSession?, APIError>) -> Void) {
        client.send(.currentSleep) { (result: Result<CurrentSleep, APIError>) in
            completion(result.map(\.session))
        }
    }

    func start(completion: @escaping (Result<SleepSession, APIError>) -> Void) {
        client.send(.startSleep, completion: completion)
    }

    func finish(
        sessionID: String,
        completion: @escaping (Result<FinishSleepResponse, APIError>) -> Void
    ) {
        client.send(.finishSleep(id: sessionID), completion: completion)
    }
}
