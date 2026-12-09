import UIKit

/// The purple night gradient used as the root view of every screen.
final class GradientBackgroundView: UIView {

    override class var layerClass: AnyClass { CAGradientLayer.self }

    override init(frame: CGRect) {
        super.init(frame: frame)
        configure()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configure()
    }

    private func configure() {
        guard let gradient = layer as? CAGradientLayer else { return }
        gradient.colors = [
            UIColor(resource: .backgroundTop).cgColor,
            UIColor(resource: .backgroundBottom).cgColor,
        ]
        gradient.startPoint = CGPoint(x: 0.5, y: 0)
        gradient.endPoint = CGPoint(x: 0.5, y: 0.75)
    }
}
