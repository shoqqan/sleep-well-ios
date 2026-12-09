import Foundation

struct ShopService {
    private let client: APIClient

    init(client: APIClient = URLSessionAPIClient.shared) {
        self.client = client
    }

    func fetchCatalog(completion: @escaping (Result<ShopCatalog, APIError>) -> Void) {
        client.send(.shopItems, completion: completion)
    }

    func purchase(_ item: ShopItem, completion: @escaping (Result<ShopCatalog, APIError>) -> Void) {
        client.send(.purchase(itemID: item.id), completion: completion)
    }

    func activate(_ item: ShopItem, completion: @escaping (Result<ShopCatalog, APIError>) -> Void) {
        client.send(.activate(itemID: item.id), completion: completion)
    }
}
