import UIKit

/// Global bar colors so every navigation and tab bar matches the night theme.
enum AppAppearance {
    static func apply() {
        let titleAttributes: [NSAttributedString.Key: Any] = [.foregroundColor: UIColor.white]
        let navigation = UINavigationBarAppearance()
        navigation.configureWithTransparentBackground()
        navigation.titleTextAttributes = titleAttributes
        navigation.largeTitleTextAttributes = titleAttributes
        UINavigationBar.appearance().standardAppearance = navigation
        UINavigationBar.appearance().scrollEdgeAppearance = navigation
        UINavigationBar.appearance().tintColor = .white
    }
}
