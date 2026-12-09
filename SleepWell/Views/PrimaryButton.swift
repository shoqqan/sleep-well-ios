import UIKit

/// The big capsule button from the design. Set `style` to switch purple/orange.
final class PrimaryButton: UIButton {

    enum Style {
        case purple
        case orange
        case secondary
    }

    var style: Style = .purple {
        didSet { applyStyle() }
    }

    /// Kept separately so switching the style never brings back an old title.
    private var titleText = ""

    override func awakeFromNib() {
        super.awakeFromNib()
        titleText = configuration?.title ?? title(for: .normal) ?? ""
        applyStyle()
    }

    /// Changes the title without losing the configured style and font.
    func setTitle(_ title: String) {
        titleText = title
        applyStyle()
    }

    private func applyStyle() {
        var config: UIButton.Configuration
        switch style {
        case .purple:
            config = .filled()
            config.baseBackgroundColor = UIColor(resource: .purple500)
        case .orange:
            config = .filled()
            config.baseBackgroundColor = UIColor(resource: .orange500)
        case .secondary:
            config = .tinted()
            config.baseBackgroundColor = .white
        }
        config.baseForegroundColor = .white
        config.cornerStyle = .capsule
        config.title = titleText
        // The storyboard also stores a state title; UIKit prefers it on state changes, so keep both in sync.
        super.setTitle(titleText, for: .normal)
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attributes in
            var updated = attributes
            updated.font = UIFont.systemFont(ofSize: 17, weight: .semibold)
            return updated
        }
        configuration = config
    }
}
