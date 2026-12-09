import Foundation

/// Every request the app can make to the SleepWell API.
enum Endpoint {
    case register(RegisterRequest)
    case login(LoginRequest)
    case me
    case updateMe(UpdateMeRequest)
    case currentSleep
    case startSleep
    case finishSleep(id: String)
    case sky(range: SkyRange)
    case skyNight(id: String)
    case shopItems
    case purchase(itemID: String)
    case activate(itemID: String)
    case communityStats

    // MARK: - Request parts

    var path: String {
        switch self {
        case .register: return "/auth/register"
        case .login: return "/auth/login"
        case .me, .updateMe: return "/me"
        case .currentSleep: return "/sleep/current"
        case .startSleep: return "/sleep/start"
        case .finishSleep(let id): return "/sleep/\(id)/finish"
        case .sky: return "/sky"
        case .skyNight(let id): return "/sky/nights/\(id)"
        case .shopItems: return "/shop/items"
        case .purchase(let itemID): return "/shop/items/\(itemID)/purchase"
        case .activate(let itemID): return "/shop/items/\(itemID)/activate"
        case .communityStats: return "/community/stats"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .register, .login, .startSleep, .finishSleep, .purchase, .activate:
            return .post
        case .updateMe:
            return .patch
        case .me, .currentSleep, .sky, .skyNight, .shopItems, .communityStats:
            return .get
        }
    }

    var queryItems: [URLQueryItem] {
        switch self {
        case .sky(let range):
            return [URLQueryItem(name: "range", value: range.rawValue)]
        default:
            return []
        }
    }

    var body: Encodable? {
        switch self {
        case .register(let request): return request
        case .login(let request): return request
        case .updateMe(let request): return request
        default: return nil
        }
    }

    /// Auth and community routes are public; everything else needs the JWT.
    var requiresAuth: Bool {
        switch self {
        case .register, .login, .communityStats: return false
        default: return true
        }
    }

    // MARK: - Building

    func makeRequest(baseURL: URL, token: String?) throws -> URLRequest {
        guard var components = URLComponents(
            url: baseURL.appendingPathComponent(path),
            resolvingAgainstBaseURL: false
        ) else {
            throw APIError.invalidURL
        }
        if !queryItems.isEmpty {
            components.queryItems = queryItems
        }
        guard let url = components.url else { throw APIError.invalidURL }

        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.timeoutInterval = 15
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        if let body {
            request.httpBody = try JSONEncoder().encode(body)
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        if requiresAuth, let token {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        return request
    }
}
