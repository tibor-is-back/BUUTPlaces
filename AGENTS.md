# Places

Places is a standalone UIKit app for iOS 26+ with its own Xcode project. On launch, it fetches the assignment JSON and displays each location’s name and coordinates in a read-only list. [Assignment JSON](https://raw.githubusercontent.com/abnamrocoesd/assignment-ios/main/locations.json)

## Folder structure

```text
Places/
├── App/
│   ├── AppDelegate.swift
│   ├── SceneDelegate.swift
│   ├── AppCoordinator.swift
│   ├── AppDependencies.swift
│   └── UITestConfiguration.swift
├── Core/
│   └── Networking/
├── DesignSystem/
│   ├── DesignSystem.swift
│   └── UIContentUnavailableConfiguration+Message.swift
├── Resources/
│   └── Localizable.xcstrings
└── Features/
    └── Places/
        ├── Data/
        │   ├── DTO/
        │   │   ├── LocationDTO.swift
        │   │   └── LocationResponse.swift
        │   └── Service/
        │       ├── LocationService.swift
        │       ├── LocationServiceError.swift
        │       └── MockLocationsService.swift
        ├── Screens/
        │   └── PlacesList/
        │       ├── CoordinatesFormatter.swift
        │       ├── MapSnapshot.swift
        │       ├── PlacesListCell.swift
        │       ├── PlacesListItemViewData.swift
        │       ├── PlacesListViewController.swift
        │       ├── PlacesListViewModel.swift
        │       ├── PlacesListViewEvent.swift
        │       └── PlacesListViewState.swift
        └── PlacesPreviewData.swift
PlacesTests/
PlacesUITests/
```

## Architecture

- Use MVVM+C. View controllers render state and forward events. View models own screen state and call injected services. Coordinators create screens and handle navigation.
- Represent user interactions and lifecycle events with a screen-specific enum. Expose one read-only `state` and one `handle(event:)` method. Keep dependencies and helpers private.

```swift
enum PlacesListViewEvent {
    case viewLoaded
    case retryTapped
}

enum PlacesListViewState {
    case loading
    case loaded([PlacesListItemViewData])
    case empty
    case error(String)
}

@Observable
final class PlacesListViewModel {
    private(set) var state: PlacesListViewState = .loading

    func handle(event: PlacesListViewEvent) async {
        // Handle the initial load or retry.
    }
}
```

- Send `.viewLoaded` from `viewDidLoad()`. Read `viewModel.state` in `updateProperties()` so UIKit tracks changes. Keep rendering separate from starting a fetch.
- The load `Task` started in `viewDidLoad()` is not stored, because the list is the root screen and never goes away. When navigation is added, keep a reference to the task and cancel it in `deinit`.

## Dependency Injection and Composition

- Use constructor-based dependency injection. Avoid singletons.
- `SceneDelegate` creates the window and starts one concrete `AppCoordinator`.
- `AppDependencies` builds the long-lived dependencies (URLSession, network client, services) and owns their configuration, such as the locations URL.
- `AppCoordinator.start()` takes services from `AppDependencies`, constructs the view model and view controller, then installs the root view controller. Together they are the composition point for the app.

## General coding rules

- Follow the project’s SwiftLint configuration. Prefer small, testable types and make classes `final` by default. Add files and abstractions when the task needs them.
- Use `UIContentUnavailableConfiguration` for loading, empty, and error states. Offer Retry on failure.
- Use code based layouting, no storyboards or xibs.
- Use the app’s design system for colours, typography, spacing, and sizes. Define these in `DesignSystem/`, using UIKit semantic colours and Dynamic Type text styles.
- Use Apple frameworks throughout.
- Localise UI text with keys following `<feature>.<screen>.<element>`. Give interactive and test-relevant elements accessibility identifiers following `<screen>.<element>`. Support Dynamic Type and meaningful VoiceOver labels.
- Map low-level errors to screen states at the appropriate boundary. Use `try?` only when failure can be ignored intentionally. Force unwraps and casts require a clear guarantee.
- In the UI use layer use localized strings.
- Do not add abstractions for hypothetical future requirements
- Create UIKit `#Preview`s for the screen states using local fixtures in `PlacesPreviewData`.
- Use Swift 6.2, async/await, and the app target’s default MainActor isolation. An `async` call can suspend on the caller’s actor. Use `@concurrent` when work should explicitly run off that actor. Use `nonisolated` to express isolation semantics. Prefer compiler-checked `Sendable` conformances.

## Code formatting

- Keep the first parameter or argument on the same line as the opening parenthesis.
- Place subsequent parameters or arguments on separate lines, vertically aligned with the first.
- Keep the closing parenthesis on the same line as the last parameter or argument.
- Apply this convention to both declarations and call sites.
- Exception: rows in test fixture tables may keep all arguments on one line.

## Testing

- Use Swift Testing for unit tests and XCUITest for UI tests.
- Every test case's structure should follow the Gherkin syntax (Given-When-Then)
- Use concise, behaviour-oriented camelCase names such as `retryAfterFailureShowsLocations`.
- Test decoding, row mapping, and state transitions. Cover a successful load, an empty response, and a failed request followed by a successful retry.
- Use local fixtures and deterministic test doubles. Wait for observable outcomes in async and UI tests. Tests should run independently of network access, timing, and execution order.
- Add a regression test for bug fixes when practical.
- XCTest requires the `test` prefix, so UI test names read like `testRetryAfterFailureShowsPlaces`.
- UI tests never hit the network. They launch the app with `-ui-testing` and a `UITEST_SCENARIO` environment variable, and in Debug builds `AppDependencies` then uses `MockLocationsService` through `UITestConfiguration`. UI tests also force US English so texts and number formats are predictable.
