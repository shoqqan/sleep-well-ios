import Foundation

struct CommunityService {
    private let client: APIClient

    init(client: APIClient = URLSessionAPIClient.shared) {
        self.client = client
    }

    func fetchStats(completion: @escaping (Result<CommunityStats, APIError>) -> Void) {
        client.send(.communityStats, completion: completion)
    }
}
