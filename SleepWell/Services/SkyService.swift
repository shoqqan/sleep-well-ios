import Foundation

struct SkyService {
    private let client: APIClient

    init(client: APIClient = URLSessionAPIClient.shared) {
        self.client = client
    }

    func fetchSky(range: SkyRange, completion: @escaping (Result<SkyResponse, APIError>) -> Void) {
        client.send(.sky(range: range), completion: completion)
    }

    func fetchNight(id: String, completion: @escaping (Result<SkyNightDetail, APIError>) -> Void) {
        client.send(.skyNight(id: id), completion: completion)
    }
}
