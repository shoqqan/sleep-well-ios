import Foundation

struct AuthService {
    private let client: APIClient
    private let tokenStore: TokenStore

    init(client: APIClient = URLSessionAPIClient.shared, tokenStore: TokenStore = TokenStore()) {
        self.client = client
        self.tokenStore = tokenStore
    }

    var isLoggedIn: Bool { tokenStore.hasToken }

    func register(
        name: String,
        email: String,
        password: String,
        completion: @escaping (Result<User, APIError>) -> Void
    ) {
        let request = RegisterRequest(
            email: email,
            password: password,
            name: name,
            timezone: TimeZone.current.identifier
        )
        authenticate(.register(request), completion: completion)
    }

    func login(
        email: String,
        password: String,
        completion: @escaping (Result<User, APIError>) -> Void
    ) {
        authenticate(.login(LoginRequest(email: email, password: password)), completion: completion)
    }

    func logout() {
        tokenStore.delete()
    }

    // MARK: - Private

    /// Register and login answer the same way: keep the token, hand back the user.
    private func authenticate(
        _ endpoint: Endpoint,
        completion: @escaping (Result<User, APIError>) -> Void
    ) {
        client.send(endpoint) { (result: Result<AuthResponse, APIError>) in
            completion(result.map { response in
                tokenStore.save(response.accessToken)
                return response.user
            })
        }
    }
}
