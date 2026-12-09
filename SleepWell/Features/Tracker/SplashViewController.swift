import UIKit

/// Shown on launch when a token exists: checks it with `/me`, then routes.
final class SplashViewController: UIViewController {

    static let storyboardID = "Splash"

    @IBOutlet private weak var stateView: StateView!

    private let userService = UserService()

    override func viewDidLoad() {
        super.viewDidLoad()
        stateView.onRetry = { [weak self] in
            self?.loadUser()
        }
        loadUser()
    }

    private func loadUser() {
        stateView.show(.loading)
        userService.fetchMe { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let user):
                self.router?.route(for: user)
            case .failure(.unauthorized):
                break // the API client already sent the user back to login
            case .failure(let error):
                self.stateView.show(.error(error.message))
            }
        }
    }
}
