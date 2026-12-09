import UIKit

/// Root of the logged-in app: Tracker, Sky and Profile tabs.
final class MainTabBarController: UITabBarController {

    override func viewDidLoad() {
        super.viewDidLoad()
        tabBar.tintColor = UIColor(resource: .purple400)
        tabBar.unselectedItemTintColor = UIColor(resource: .gray400)
    }
}
