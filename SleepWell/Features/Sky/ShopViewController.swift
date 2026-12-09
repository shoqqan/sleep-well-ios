import UIKit

/// Sky shop: buy sky objects with coins and choose which one grows tonight.
final class ShopViewController: UIViewController, AlertPresenting {

    @IBOutlet private weak var balanceLabel: UILabel!
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var stateView: StateView!

    /// Sends the updated catalog back to the screen that opened the shop.
    var onCatalogChanged: ((ShopCatalog) -> Void)?

    private let shopService = ShopService()
    private var catalog: ShopCatalog?

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        stateView.onRetry = { [weak self] in
            self?.loadCatalog()
        }
        loadCatalog()
    }

    // MARK: - Private

    private func loadCatalog() {
        stateView.render(ViewState<ShopCatalog>.loading)
        shopService.fetchCatalog { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let catalog):
                self.show(catalog)
            case .failure(let error):
                self.stateView.render(ViewState<ShopCatalog>.error(error.message))
            }
        }
    }

    private func show(_ catalog: ShopCatalog) {
        self.catalog = catalog
        balanceLabel.text = catalog.coins.formatted()
        tableView.reloadData()
        stateView.render(catalog.items.isEmpty
            ? ViewState<ShopCatalog>.empty("The shop is empty right now.")
            : .loaded(catalog))
    }

    /// Runs a purchase or activation and reports the new catalog back.
    private func perform(
        _ request: (@escaping (Result<ShopCatalog, APIError>) -> Void) -> Void
    ) {
        tableView.isUserInteractionEnabled = false
        request { [weak self] result in
            guard let self else { return }
            self.tableView.isUserInteractionEnabled = true
            switch result {
            case .success(let catalog):
                self.show(catalog)
                self.onCatalogChanged?(catalog)
            case .failure(let error):
                self.showError(error.message)
            }
        }
    }

    private func buy(_ item: ShopItem) {
        confirm(
            title: "Buy \(item.name)?",
            message: "It costs \(item.price.formatted()) coins and will grow on your sky after good nights.",
            confirmTitle: "Buy for \(item.price.formatted())"
        ) { [weak self, shopService] in
            self?.perform { completion in shopService.purchase(item, completion: completion) }
        }
    }
}

// MARK: - UITableViewDataSource

extension ShopViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        catalog?.items.count ?? 0
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(
            withIdentifier: ShopItemCell.reuseIdentifier,
            for: indexPath
        ) as! ShopItemCell
        if let catalog {
            cell.configure(with: catalog.items[indexPath.row], balance: catalog.coins)
        }
        cell.delegate = self
        return cell
    }
}

// MARK: - ShopItemCellDelegate

extension ShopViewController: ShopItemCellDelegate {
    func shopItemCellDidTapAction(_ cell: ShopItemCell) {
        guard
            let catalog,
            let indexPath = tableView.indexPath(for: cell)
        else { return }
        let item = catalog.items[indexPath.row]

        switch item.state(balance: catalog.coins) {
        case .buyable:
            buy(item)
        case .owned:
            perform { [shopService] completion in shopService.activate(item, completion: completion) }
        case .active, .tooExpensive:
            break
        }
    }
}
