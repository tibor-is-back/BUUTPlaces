import XCTest

extension XCUIApplication {
    /// The responses the app's mocked locations service can give.
    /// The raw values match `UITestConfiguration.Scenario` in the app.
    enum Scenario: String {
        case loaded
        case empty
        case offline
        case serverError
        case serverErrorThenLoaded
        case loading
    }

    /// Launches the app against the mocked locations service instead of the network,
    /// in US English so texts and number formats don't depend on the simulator's settings.
    func launch(scenario: Scenario) {
        launchArguments = ["-ui-testing", "-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
        launchEnvironment["UITEST_SCENARIO"] = scenario.rawValue
        launch()
    }
}
