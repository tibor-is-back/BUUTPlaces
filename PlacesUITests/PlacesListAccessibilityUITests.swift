import XCTest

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

    @MainActor
    private func performAudit(in app: XCUIApplication) throws {
        try app.performAccessibilityAudit { issue in
            print("Accessibility issue: \(issue.auditType) – \(issue.compactDescription) – \(String(describing: issue.element))")
            return false
        }
    }
}
