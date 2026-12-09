import Foundation

struct ShopItem: Decodable, Equatable {
    let id: String
    let slug: String
    let name: String
    let imageURL: URL?
    let description: String
    let price: Int
    let owned: Bool
    let active: Bool

    enum CodingKeys: String, CodingKey {
        case id, slug, name, description, price, owned, active
        case imageURL = "image_url"
    }

    /// What the shop row should offer for this item.
    enum State: Equatable {
        case active
        case owned
        case buyable
        case tooExpensive
    }

    func state(balance: Int) -> State {
        if active { return .active }
        if owned { return .owned }
        return balance >= price ? .buyable : .tooExpensive
    }
}

struct ShopCatalog: Decodable, Equatable {
    let coins: Int
    let items: [ShopItem]
}
