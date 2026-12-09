import UIKit

/// Static terms of use, presented modally from the profile.
final class TermsViewController: UIViewController {

    @IBAction private func closeTapped(_ sender: UIButton) {
        dismiss(animated: true)
    }
}
