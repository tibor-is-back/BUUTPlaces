import XCTest

extension XCUIApplication {
    /// The raw values match `UITestConfiguration.Scenario` in the app.
    enum Scenario: String {
        case loaded
        case empty
        case offline
        case serverError
        case serverErrorThenLoaded
        case loading
    }

    /// Forces US English, so texts and number formats don't depend on the simulator's settings.
    func launch(scenario: Scenario) {
        launchArguments = ["-ui-testing", "-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
        launchEnvironment["UITEST_SCENARIO"] = scenario.rawValue
        launch()
    }
}
