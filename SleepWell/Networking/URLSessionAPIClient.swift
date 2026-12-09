import Foundation

/// Talks to the real backend with URLSession.
/// A class because the whole app shares one instance: one session, one token store
/// and one place that reacts to an expired token.
final class URLSessionAPIClient: APIClient {

    static let shared = URLSessionAPIClient(baseURL: AppConfig.apiBaseURL)

    /// Called on the main queue when the server answers 401 to an authorized request.
    var onUnauthorized: (() -> Void)?

    private let baseURL: URL
    private let session: URLSession
    private let tokenStore: TokenStore
    private let decoder: JSONDecoder

    init(
        baseURL: URL,
        session: URLSession = .shared,
        tokenStore: TokenStore = TokenStore(),
        decoder: JSONDecoder = .api
    ) {
        self.baseURL = baseURL
        self.session = session
        self.tokenStore = tokenStore
        self.decoder = decoder
    }

    func send<Response: Decodable>(
        _ endpoint: Endpoint,
        completion: @escaping (Result<Response, APIError>) -> Void
    ) {
        let request: URLRequest
        do {
            request = try endpoint.makeRequest(baseURL: baseURL, token: tokenStore.token)
        } catch {
            completion(.failure(.invalidURL))
            return
        }

        session.dataTask(with: request) { [weak self] data, response, error in
            guard let self else { return }
            let result: Result<Response, APIError> = self.handle(
                data: data,
                response: response,
                error: error,
                endpoint: endpoint
            )
            // UIKit may only be touched on the main thread.
            DispatchQueue.main.async {
                if case .failure(.unauthorized) = result, endpoint.requiresAuth {
                    self.onUnauthorized?()
                }
                completion(result)
            }
        }.resume()
    }

    // MARK: - Private

    private func handle<Response: Decodable>(
        data: Data?,
        response: URLResponse?,
        error: Error?,
        endpoint: Endpoint
    ) -> Result<Response, APIError> {
        if let error {
            let isTimeout = (error as? URLError)?.code == .timedOut
            return .failure(.network(isTimeout
                ? "The server is taking too long to answer. Try again."
                : "No connection to the server. Check your internet and try again."))
        }
        guard let http = response as? HTTPURLResponse, let data else {
            return .failure(.network("Empty response."))
        }

        guard (200..<300).contains(http.statusCode) else {
            let message = (try? decoder.decode(APIErrorResponse.self, from: data))?.message
                ?? HTTPURLResponse.localizedString(forStatusCode: http.statusCode)
            if http.statusCode == 401 {
                return .failure(.unauthorized(message))
            }
            return .failure(.server(status: http.statusCode, message: message))
        }

        do {
            return .success(try decoder.decode(Response.self, from: data))
        } catch {
            return .failure(.decoding)
        }
    }
}
