import UIKit

/// Decides which part of the app is on screen: auth, onboarding or the main tabs.
/// A class because it owns the window and must stay the same object for the whole session.
final class AppRouter {

    private let window: UIWindow
    private let authService: AuthService

    init(window: UIWindow, authService: AuthService = AuthService()) {
        self.window = window
        self.authService = authService
    }

    func start() {
        URLSessionAPIClient.shared.onUnauthorized = { [weak self] in
            self?.logout()
        }
        if AppConfig.shouldResetSession {
            authService.logout()
        }
        if authService.isLoggedIn {
            showSplash()
        } else {
            showAuth()
        }
        window.makeKeyAndVisible()
    }

    /// After login, registration or the splash check.
    func route(for user: User) {
        if user.onboarded {
            showMain()
        } else {
            showOnboarding()
        }
    }

    func showMain() {
        setRoot(Storyboard.main.instantiateInitialViewController())
    }

    func showOnboarding() {
        setRoot(Storyboard.onboarding.instantiateInitialViewController())
    }

    func showAuth() {
        setRoot(Storyboard.auth.instantiateInitialViewController())
    }

    func logout() {
        authService.logout()
        ReminderScheduler().disable()
        showAuth()
    }

    // MARK: - Private

    private func showSplash() {
        let splash = Storyboard.main.instantiateViewController(identifier: SplashViewController.storyboardID)
        setRoot(splash)
    }

    private func setRoot(_ viewController: UIViewController?) {
        guard let viewController else { return }
        let isFirstScreen = window.rootViewController == nil
        window.rootViewController = viewController
        guard !isFirstScreen else { return }
        UIView.transition(with: window, duration: 0.3, options: .transitionCrossDissolve, animations: nil)
    }
}

/// The app's storyboards, so names are typed once.
enum Storyboard {
    static let auth = UIStoryboard(name: "Auth", bundle: nil)
    static let onboarding = UIStoryboard(name: "Onboarding", bundle: nil)
    static let main = UIStoryboard(name: "Main", bundle: nil)
}
