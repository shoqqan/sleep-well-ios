import Foundation

/// Values that come from Config.xcconfig through Info.plist.
/// UI tests can override them with launch arguments (`-APIBaseURLOverride <url>`, `-uiTestReset YES`).
enum AppConfig {
    static let fallbackBaseURL = URL(fileURLWithPath: "/")

    static var apiBaseURL: URL {
        if let override = UserDefaults.standard.string(forKey: "APIBaseURLOverride"),
           let url = URL(string: override) {
            return url
        }
        guard
            let value = Bundle.main.object(forInfoDictionaryKey: "APIBaseURL") as? String,
            let url = URL(string: value)
        else {
            assertionFailure("APIBaseURL is missing in Info.plist")
            return fallbackBaseURL
        }
        return url
    }

    /// UI tests start from a logged-out state.
    static var shouldResetSession: Bool {
        UserDefaults.standard.bool(forKey: "uiTestReset")
    }
}
