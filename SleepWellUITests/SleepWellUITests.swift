import XCTest

/// Walks every screen and saves screenshots for the README.
/// Needs the backend on http://localhost:3000 with `pnpm db:seed:demo`.
final class SleepWellUITests: XCTestCase {

    private var app: XCUIApplication!

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
        app = XCUIApplication()
    }

    // MARK: - Flows

    /// New account: sign up → onboarding → empty sky → a short night → reward.
    func test1_NewUserFlow() {
        launch(reset: true)
        screenshot("01-welcome")

        app.buttons["welcome.getStarted"].tap()
        screenshot("02-register")
        type("signUp.nameField", "Test Dreamer")
        type("signUp.emailField", "ui-\(Int(Date().timeIntervalSince1970))@sleepwell.test")
        type("signUp.passwordField", "sleepwell123", secure: true)
        app.buttons["signUp.submit"].tap()
        relaunchAfterAuth(expecting: app.buttons["onboarding.continue1"])

        waitFor(app.pickerWheels.firstMatch)
        screenshot("03-onboarding-birth-year")
        app.buttons["onboarding.continue1"].tap()
        waitFor(app.buttons["onboarding.option1"])
        app.buttons["onboarding.option1"].tap()
        screenshot("04-onboarding-sleep-goal")
        app.buttons["onboarding.continue2"].tap()
        waitFor(app.buttons["onboarding.finish"])
        screenshot("05-onboarding-schedule")
        app.buttons["onboarding.finish"].tap()

        waitFor(app.buttons["tracker.main"])
        waitForContent()
        screenshot("06-tracker-awake")

        app.tabBars.buttons["Sky"].tap()
        waitFor(app.staticTexts["No nights this week yet.\nTrack tonight to grow your sky."])
        screenshot("07-sky-empty")

        app.tabBars.buttons["Tracker"].tap()
        app.buttons["tracker.main"].tap()
        waitFor(app.staticTexts["Sleeping…"])
        screenshot("08-tracker-sleeping")
        app.buttons["tracker.main"].tap()
        waitFor(app.alerts.firstMatch)
        screenshot("09-too-early-alert")
        app.alerts.buttons["Wake up anyway"].tap()
        waitFor(app.buttons["reward.claim"])
        screenshot("10-reward")
        app.buttons["reward.claim"].tap()
    }

    /// Demo account with 30 nights: sky, night detail, shop, schedule, profile, terms.
    func test2_DemoUserFlow() {
        launch(reset: true)
        app.buttons["welcome.login"].tap()
        screenshot("11-login")
        type("login.emailField", "demo@sleepwell.app")
        type("login.passwordField", "sleepwell123", secure: true)
        app.buttons["login.submit"].tap()
        relaunchAfterAuth(expecting: app.buttons["tracker.main"])

        waitFor(app.buttons["tracker.main"])
        waitForContent()
        screenshot("12-tracker-demo")
        app.buttons["tracker.schedule"].tap()
        waitFor(app.buttons["schedule.save"])
        screenshot("13-schedule-modal")
        app.buttons["schedule.cancel"].tap()

        app.tabBars.buttons["Sky"].tap()
        let firstNight = app.collectionViews["sky.collection"].cells.firstMatch
        waitFor(firstNight)
        sleep(1)
        screenshot("14-sky-week")
        app.segmentedControls["sky.range"].buttons["Month"].tap()
        sleep(2)
        screenshot("15-sky-month")
        firstNight.tap()
        waitFor(app.staticTexts["detail.description"])
        sleep(1)
        screenshot("16-night-detail")
        app.navigationBars.buttons.firstMatch.tap()

        app.buttons["sky.shop"].tap()
        waitFor(app.tables["shop.table"].cells.firstMatch)
        sleep(1)
        screenshot("17-shop")
        app.navigationBars.buttons.firstMatch.tap()

        app.tabBars.buttons["Profile"].tap()
        waitFor(app.staticTexts["profile.name"])
        screenshot("18-profile")
        app.buttons["profile.terms"].tap()
        waitFor(app.buttons["terms.close"])
        screenshot("19-terms")
        app.buttons["terms.close"].tap()
    }

    /// Error and loading states: point the app at servers that fail or never answer.
    func test3_ErrorAndLoadingStates() {
        // Still logged in as the demo user from the previous test.
        launch(reset: false, baseURL: "http://10.255.255.1")
        sleep(1)
        screenshot("20-loading")
        app.terminate()

        launch(reset: false, baseURL: "http://localhost:9")
        waitFor(app.buttons["state.retry"])
        screenshot("21-error")
    }

    // MARK: - Helpers

    private func launch(reset: Bool, baseURL: String? = nil) {
        app.launchArguments = ["-uiTestReset", reset ? "YES" : "NO"]
        if let baseURL {
            app.launchArguments += ["-APIBaseURLOverride", baseURL]
        }
        app.launch()
    }

    /// iOS shows an invisible "Save password?" window after a login that swallows taps.
    /// The token is already in the Keychain, so a relaunch lands on the same screen without it.
    private func relaunchAfterAuth(expecting element: XCUIElement) {
        waitFor(element)
        app.terminate()
        launch(reset: false)
        waitFor(element)
    }

    private func type(_ identifier: String, _ text: String, secure: Bool = false) {
        let field = secure ? app.secureTextFields[identifier] : app.textFields[identifier]
        waitFor(field)
        guard secure else {
            field.tap()
            field.typeText(text)
            return
        }
        // The simulator may cover new-password fields with "Use Strong Password?";
        // close it and type again until the text really lands in the field.
        for _ in 0..<3 {
            field.tap()
            let closeSuggestion = app.buttons["xmark"]
            if closeSuggestion.waitForExistence(timeout: 3) {
                closeSuggestion.tap()
                field.tap()
            }
            field.typeText(text)
            if let value = field.value as? String, value.count == text.count { return }
            field.clearSecureText()
        }
        XCTFail("Could not type into \(identifier)")
    }

    private func waitFor(_ element: XCUIElement, timeout: TimeInterval = 15) {
        XCTAssertTrue(element.waitForExistence(timeout: timeout), "\(element) did not appear")
    }

    /// Waits until the loading overlay is gone so taps reach the content.
    private func waitForContent(timeout: TimeInterval = 15) {
        let overlay = app.otherElements["state.view"]
        let gone = expectation(for: NSPredicate(format: "exists == false"), evaluatedWith: overlay)
        wait(for: [gone], timeout: timeout)
        sleep(2) // root view controller cross-dissolve
    }

    private func screenshot(_ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}

private extension XCUIElement {
    func clearSecureText() {
        guard let value = value as? String, !value.isEmpty else { return }
        typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: value.count))
    }
}
