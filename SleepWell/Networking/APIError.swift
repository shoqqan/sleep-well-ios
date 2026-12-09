import Foundation

/// Everything that can go wrong with a request, already turned into a message the user can read.
enum APIError: Error, Equatable {
    case invalidURL
    case network(String)
    case unauthorized(String)
    case server(status: Int, message: String)
    case decoding

    var message: String {
        switch self {
        case .invalidURL:
            return "Something is wrong with the server address."
        case .network(let reason):
            return reason
        case .unauthorized(let message), .server(_, let message):
            return message
        case .decoding:
            return "The server sent data the app could not read."
        }
    }
}

/// The backend sends every error as `{ "status": 400, "message": "..." }`.
struct APIErrorResponse: Decodable {
    let status: Int
    let message: String
}
