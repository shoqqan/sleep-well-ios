import UIKit

/// Shared alerts so no screen builds UIAlertController by hand.
protocol AlertPresenting: UIViewController {}

extension AlertPresenting {
    func showError(_ message: String, title: String = "Something went wrong") {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    func confirm(
        title: String,
        message: String,
        confirmTitle: String,
        cancelTitle: String = "Cancel",
        isDestructive: Bool = false,
        onConfirm: @escaping () -> Void
    ) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: cancelTitle, style: .cancel))
        alert.addAction(UIAlertAction(
            title: confirmTitle,
            style: isDestructive ? .destructive : .default
        ) { _ in onConfirm() })
        present(alert, animated: true)
    }
}
