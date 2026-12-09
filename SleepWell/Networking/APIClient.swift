import Foundation

/// Anything that can perform an `Endpoint` and decode its JSON.
/// The app uses `URLSessionAPIClient`; tests use `MockAPIClient`.
protocol APIClient {
    func send<Response: Decodable>(
        _ endpoint: Endpoint,
        completion: @escaping (Result<Response, APIError>) -> Void
    )
}
