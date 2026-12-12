import XCTest

// The mocked service returns the app's preview locations: Amsterdam, Mumbai, Copenhagen and an unnamed place.
// Texts shown through UIContentUnavailableConfiguration can't carry accessibility identifiers,
// so those elements are found by their English text.
final class PlacesListUITests: XCTestCase {
    private let timeout: TimeInterval = 5

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testLoadedResponseShowsPlaces() {
        // Given
        let app = XCUIApplication()
        let scenario = XCUIApplication.Scenario.loaded

        // When
        app.launch(scenario: scenario)

        // Then
        let firstCell = app.cells["placesList.cell.0"]
        XCTAssertTrue(firstCell.waitForExistence(timeout: timeout))
        XCTAssertEqual(firstCell.label, "Amsterdam")
        XCTAssertEqual(app.cells["placesList.cell.3"].label, "Unknown place")
    }

    @MainActor
    func testPlaceReadsItsCoordinatesToVoiceOver() {
        // Given
        let app = XCUIApplication()
        let scenario = XCUIApplication.Scenario.loaded

        // When
        app.launch(scenario: scenario)

        // Then
        let firstCell = app.cells["placesList.cell.0"]
        XCTAssertTrue(firstCell.waitForExistence(timeout: timeout))
        XCTAssertEqual(firstCell.value as? String, "Latitude 52.35 degrees north, longitude 4.83 degrees east")
    }

    @MainActor
    func testEmptyResponseShowsEmptyState() {
        // Given
        let app = XCUIApplication()
        let scenario = XCUIApplication.Scenario.empty

        // When
        app.launch(scenario: scenario)

        // Then
        XCTAssertTrue(app.staticTexts["No places found"].waitForExistence(timeout: timeout))
        XCTAssertFalse(app.cells["placesList.cell.0"].exists)
    }

    @MainActor
    func testOfflineFailureShowsOfflineMessageWithRetry() {
        // Given
        let app = XCUIApplication()
        let scenario = XCUIApplication.Scenario.offline

        // When
        app.launch(scenario: scenario)

        // Then
        let message = "No internet connection. Check your connection and try again."
        XCTAssertTrue(app.staticTexts[message].waitForExistence(timeout: timeout))
        XCTAssertTrue(app.buttons["Retry"].exists)
    }

    @MainActor
    func testServerFailureShowsGenericMessage() {
        // Given
        let app = XCUIApplication()
        let scenario = XCUIApplication.Scenario.serverError

        // When
        app.launch(scenario: scenario)

        // Then
        XCTAssertTrue(app.staticTexts["Something went wrong. Please try again."].waitForExistence(timeout: timeout))
    }

    @MainActor
    func testRetryAfterFailureShowsPlaces() {
        // Given
        let app = XCUIApplication()
        app.launch(scenario: .serverErrorThenLoaded)
        let retryButton = app.buttons["Retry"]
        XCTAssertTrue(retryButton.waitForExistence(timeout: timeout))

        // When
        retryButton.tap()

        // Then
        XCTAssertTrue(app.cells["placesList.cell.0"].waitForExistence(timeout: timeout))
        XCTAssertFalse(retryButton.exists)
    }

    @MainActor
    func testSlowResponseShowsLoadingState() {
        // Given
        let app = XCUIApplication()
        let scenario = XCUIApplication.Scenario.loading

        // When
        app.launch(scenario: scenario)

        // Then
        XCTAssertTrue(app.activityIndicators.firstMatch.waitForExistence(timeout: timeout))
        XCTAssertFalse(app.cells["placesList.cell.0"].exists)
    }
}
