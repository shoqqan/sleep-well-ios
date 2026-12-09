import Foundation
@testable import SleepWell

/// Answers requests with canned JSON instead of going to the network.
final class MockAPIClient: APIClient {
    var responses: [String: Result<Data, APIError>] = [:]
    private(set) var requestedPaths: [String] = []

    func stub(_ path: String, json: String) {
        responses[path] = .success(Data(json.utf8))
    }

    func stub(_ path: String, error: APIError) {
        responses[path] = .failure(error)
    }

    func send<Response: Decodable>(
        _ endpoint: Endpoint,
        completion: @escaping (Result<Response, APIError>) -> Void
    ) {
        requestedPaths.append(endpoint.path)
        guard let response = responses[endpoint.path] else {
            completion(.failure(.server(status: 404, message: "No stub for \(endpoint.path)")))
            return
        }
        completion(response.flatMap { data in
            do {
                return .success(try JSONDecoder.api.decode(Response.self, from: data))
            } catch {
                return .failure(.decoding)
            }
        })
    }
}
