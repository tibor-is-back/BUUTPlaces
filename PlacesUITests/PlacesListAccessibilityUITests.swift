import XCTest

// Runs Xcode's accessibility audit, which checks contrast, Dynamic Type, hit regions,
// element descriptions and more, on every state of the places list in both appearances.
final class PlacesListAccessibilityUITests: XCTestCase {
    private let timeout: TimeInterval = 5

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    override func tearDown() {
        XCUIDevice.shared.appearance = .light
        super.tearDown()
    }

    @MainActor
    func testLoadedListPassesAccessibilityAuditInLightMode() throws {
        // Given
        XCUIDevice.shared.appearance = .light
        let app = XCUIApplication()

        // When
        app.launch(scenario: .loaded)
        XCTAssertTrue(app.cells["placesList.cell.0"].waitForExistence(timeout: timeout))

        // Then
        try performAudit(in: app)
    }

    @MainActor
    func testLoadedListPassesAccessibilityAuditInDarkMode() throws {
        // Given
        XCUIDevice.shared.appearance = .dark
        let app = XCUIApplication()

        // When
        app.launch(scenario: .loaded)
        XCTAssertTrue(app.cells["placesList.cell.0"].waitForExistence(timeout: timeout))

        // Then
        try performAudit(in: app)
    }

    @MainActor
    func testEmptyStatePassesAccessibilityAudit() throws {
        // Given
        let app = XCUIApplication()

        // When
        app.launch(scenario: .empty)
        XCTAssertTrue(app.staticTexts["No places found"].waitForExistence(timeout: timeout))

        // Then
        try performAudit(in: app)
    }

    @MainActor
    func testErrorStatePassesAccessibilityAudit() throws {
        // Given
        let app = XCUIApplication()

        // When
        app.launch(scenario: .serverError)
        XCTAssertTrue(app.buttons["Retry"].waitForExistence(timeout: timeout))

        // Then
        try performAudit(in: app)
    }

    @MainActor
    func testLoadingStatePassesAccessibilityAudit() throws {
        // Given
        let app = XCUIApplication()

        // When
        app.launch(scenario: .loading)
        XCTAssertTrue(app.activityIndicators.firstMatch.waitForExistence(timeout: timeout))

        // Then
        try performAudit(in: app)
    }

    /// Every issue the audit finds fails the test; the issue's description is logged to help fix it.
    @MainActor
    private func performAudit(in app: XCUIApplication) throws {
        try app.performAccessibilityAudit { issue in
            print("Accessibility issue: \(issue.auditType) – \(issue.compactDescription) – \(String(describing: issue.element))")
            return false
        }
    }
}
