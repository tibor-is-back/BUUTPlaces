#if DEBUG
import Foundation

/// Lets UI tests run the app against a mocked locations service instead of the network.
/// A UI test passes the `-ui-testing` launch argument and picks a scenario in the `UITEST_SCENARIO` environment variable.
enum UITestConfiguration {
    static let launchArgument = "-ui-testing"
    static let scenarioEnvironmentKey = "UITEST_SCENARIO"

    // The raw values are repeated in the UI test target, which can't import the app.
    enum Scenario: String {
        case loaded
        case empty
        case offline
        case serverError
        case serverErrorThenLoaded
        case loading
    }

    /// Returns the mocked service, or `nil` when the app wasn't launched by a UI test.
    static func makeLocationsService(processInfo: ProcessInfo = .processInfo) -> LocationsService? {
        guard processInfo.arguments.contains(launchArgument) else { return nil }

        let scenario = processInfo.environment[scenarioEnvironmentKey].flatMap(Scenario.init(rawValue:)) ?? .loaded
        let locations = PlacesPreviewData.locations
        switch scenario {
        case .loaded:
            return MockLocationsService(behavior: .success(locations))
        case .empty:
            return MockLocationsService(behavior: .success([]))
        case .offline:
            return MockLocationsService(behavior: .failure(.offline))
        case .serverError:
            return MockLocationsService(behavior: .failure(.serverError))
        case .serverErrorThenLoaded:
            return MockLocationsService(behavior: .failureThenSuccess(.serverError,
                                                                      locations))
        case .loading:
            return MockLocationsService(behavior: .loading)
        }
    }
}
#endif
