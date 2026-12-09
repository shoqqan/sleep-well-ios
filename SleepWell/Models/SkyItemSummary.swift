import Foundation

/// A sky object (star, moon, comet...) as it appears on nights and on the user.
struct SkyItemSummary: Decodable, Equatable {
    let id: String
    let slug: String
    let name: String
    let imageURL: URL?

    enum CodingKeys: String, CodingKey {
        case id, slug, name
        case imageURL = "image_url"
    }
}
