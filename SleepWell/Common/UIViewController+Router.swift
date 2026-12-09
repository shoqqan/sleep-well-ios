import UIKit

extension UIViewController {
    /// The app router that owns this screen's window.
    var router: AppRouter? {
        (view.window?.windowScene?.delegate as? SceneDelegate)?.router
    }
}
