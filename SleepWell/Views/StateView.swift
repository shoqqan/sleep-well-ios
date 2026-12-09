import UIKit

/// Loading / empty / error overlay. Its layout lives in StateView.xib,
/// so every screen gets the same states without repeating any code.
final class StateView: UIView {

    enum Mode: Equatable {
        case hidden
        case loading
        case message(String)
        case error(String)
    }

    @IBOutlet private var contentView: UIView!
    @IBOutlet private weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet private weak var iconView: UIImageView!
    @IBOutlet private weak var messageLabel: UILabel!
    @IBOutlet private weak var retryButton: UIButton!

    /// Called when the user taps "Try again".
    var onRetry: (() -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        loadContent()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        loadContent()
    }

    func show(_ mode: Mode) {
        isHidden = mode == .hidden
        switch mode {
        case .hidden:
            activityIndicator.stopAnimating()
        case .loading:
            activityIndicator.startAnimating()
            setMessage(nil, icon: nil, canRetry: false)
        case .message(let text):
            activityIndicator.stopAnimating()
            setMessage(text, icon: "moon.zzz", canRetry: false)
        case .error(let text):
            activityIndicator.stopAnimating()
            setMessage(text, icon: "wifi.exclamationmark", canRetry: true)
        }
    }

    /// Maps a screen's `ViewState` onto the overlay.
    func render<Content>(_ state: ViewState<Content>) {
        switch state {
        case .loading: show(.loading)
        case .loaded: show(.hidden)
        case .empty(let text): show(.message(text))
        case .error(let text): show(.error(text))
        }
    }

    // MARK: - Private

    @IBAction private func retryTapped(_ sender: UIButton) {
        onRetry?()
    }

    private func loadContent() {
        Bundle.main.loadNibNamed("StateView", owner: self)
        contentView.frame = bounds
        contentView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        addSubview(contentView)
    }

    private func setMessage(_ text: String?, icon: String?, canRetry: Bool) {
        messageLabel.text = text
        messageLabel.isHidden = text == nil
        iconView.image = icon.flatMap { UIImage(systemName: $0) }
        iconView.isHidden = icon == nil
        retryButton.isHidden = !canRetry
    }
}
