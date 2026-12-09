import UIKit

/// Lets the shop screen react to the button inside a row.
protocol ShopItemCellDelegate: AnyObject {
    func shopItemCellDidTapAction(_ cell: ShopItemCell)
}

final class ShopItemCell: UITableViewCell {

    static let reuseIdentifier = "ShopItemCell"

    @IBOutlet private weak var cardView: UIView!
    @IBOutlet private weak var itemImageView: UIImageView!
    @IBOutlet private weak var nameLabel: UILabel!
    @IBOutlet private weak var detailLabel: UILabel!
    @IBOutlet private weak var actionButton: UIButton!

    weak var delegate: ShopItemCellDelegate?

    override func prepareForReuse() {
        super.prepareForReuse()
        itemImageView.cancelSkyImage()
        delegate = nil
    }

    func configure(with item: ShopItem, balance: Int) {
        nameLabel.text = item.name
        itemImageView.setSkyImage(item.imageURL)

        let state = item.state(balance: balance)
        detailLabel.text = Self.detailText(for: item, state: state)
        detailLabel.textColor = state == .active ? UIColor(resource: .purple300) : UIColor(resource: .gray400)
        cardView.layer.borderWidth = state == .active ? 1.5 : 0
        cardView.layer.borderColor = UIColor(resource: .purple400).cgColor
        contentView.alpha = state == .tooExpensive ? 0.5 : 1

        var config = UIButton.Configuration.filled()
        config.cornerStyle = .capsule
        config.title = Self.buttonTitle(for: state)
        config.baseForegroundColor = state == .owned ? UIColor(resource: .purple500) : .white
        config.baseBackgroundColor = state == .owned ? .white : UIColor(resource: .purple500)
        if state == .active {
            config.title = nil
            config.image = UIImage(systemName: "checkmark.circle")
            config.baseBackgroundColor = UIColor(resource: .cardBackground)
        }
        actionButton.configuration = config
        actionButton.isEnabled = state == .owned || state == .buyable
    }

    // MARK: - Private

    @IBAction private func actionTapped(_ sender: UIButton) {
        delegate?.shopItemCellDidTapAction(self)
    }

    private static func detailText(for item: ShopItem, state: ShopItem.State) -> String {
        switch state {
        case .active: return "On your sky"
        case .owned: return "Owned"
        case .buyable, .tooExpensive: return "\(item.price.formatted()) coins"
        }
    }

    private static func buttonTitle(for state: ShopItem.State) -> String? {
        switch state {
        case .active: return nil
        case .owned: return "Use"
        case .buyable, .tooExpensive: return "Buy"
        }
    }
}
