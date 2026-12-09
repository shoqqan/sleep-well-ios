import UIKit

/// A rounded translucent card, the building block of most rows in the design.
final class CardView: UIView {

    override func awakeFromNib() {
        super.awakeFromNib()
        backgroundColor = UIColor(resource: .cardBackground)
        layer.cornerRadius = 16
        layer.cornerCurve = .continuous
        clipsToBounds = true
    }
}
