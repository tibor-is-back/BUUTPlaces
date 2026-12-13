# Places

A UIKit app that lists the locations from the [assignment JSON](https://raw.githubusercontent.com/abnamrocoesd/assignment-ios/main/locations.json).

| Light mode | Dark mode |
| --- | --- |
| ![Places in light mode](LightMode.gif) | ![Places in dark mode](DarkMode.gif) |

## App Features

- A two-column grid of place cards, which switches to one column at accessibility text sizes
- A satellite map snapshot on each card, with a pin on the location and a placeholder while it loads
- Coordinates with hemispheres (`52.35° N · 4.83° E`), formatted for the device locale and read out in words by VoiceOver
- Loading, empty, and error states with retry, with a separate message for being offline
- Light and dark appearance, Dynamic Type, and VoiceOver support

## Design Considerations

- The project uses the latest Xcode (27.2) with Swift 6 mode enabled
- All layers of the application are tested:
  - the business logic and helper classes are unit tested
  - the presentation layer has UI tests and full accessibility audit tests
- The project is built with Swift concurrency (networking, decoding, and error mapping run off the main actor through `@concurrent` services)
- The application uses UIKit, with a custom design system
- The map snapshots are deliberately simple, since they are a decorative extra:
  - There is no image cache (for example `NSCache`), so every card renders its map again when it is configured
  - The cell loads its own image through the static `MapSnapshot` helper, instead of an injected, protocol-based provider. As a result, there is no seam to test it, and it has no tests
  - The snapshot task is cancelled only in `prepareForReuse()` and when the cell is configured again, not when a card scrolls off screen or the screen goes away. That is fine for the never-dismissed root screen

## SwiftUI version

A complete SwiftUI version of the original ABN AMRO assignment, with extended functionality, [can be found here](https://github.com/tibor-is-back/franx-home-assignment).

## Running the app

1. Open `Places.xcodeproj` from the repository root.
2. Select the `Places` scheme and an iOS 26 or newer simulator, then run.

No further setup is needed. The app fetches the locations on launch, so it needs a network connection.

## Running the tests

Open `Places.xcodeproj` and select the `Places` scheme. Use Product → Test (⌘U) to run the tests, or select individual tests in the Test navigator.

- **PlacesTests**: Swift Testing unit tests.
- **PlacesUITests**: XCUITest for the places list and accessibility audits.

UI tests launch the app with the `-ui-testing` argument and choose a scenario with the `UITEST_SCENARIO` environment variable (`loaded`, `empty`, `offline`, `serverError`, `serverErrorThenLoaded`, or `loading`). In Debug builds, `AppDependencies` then uses `MockLocationsService`, so no network is required for the list. The production ViewModel and view controller are still used.

To explore the same offline data manually, add `-ui-testing` to the scheme's Run → Arguments Passed On Launch. Without `UITEST_SCENARIO`, the `loaded` scenario is used.

## Folder structure

```text
├── Places/                    App target
│   ├── App/                   AppDelegate, SceneDelegate, AppCoordinator, AppDependencies, and UITestConfiguration
│   ├── Assets.xcassets/       App icon, launch image, and launch background colour
│   ├── Base.lproj/            LaunchScreen.storyboard
│   ├── Core/
│   │   └── Networking/        Network client, errors, and response mapping
│   ├── DesignSystem/          Colours, spacing, sizes, fonts, and content-unavailable styling
│   ├── Features/
│   │   └── Places/            DTOs, service, mock service, preview data, and the places list screen
│   └── Resources/             Localizable.xcstrings
├── PlacesTests/               Swift Testing unit tests
├── PlacesUITests/             XCUITest
├── AGENTS.md                  Architecture and coding rules for the project
└── .swiftlint.yml
```

Screen contracts are separated into `ViewController`, `ViewModel`, `ViewState`, and `ViewEvent` files. Each cell renders a `PlacesListItemViewData` that the ViewModel has already formatted.

## Architecture

**MVVM+C**:

**ViewController → ViewModel → LocationsService → NetworkClient (URLSession)**

**ViewController / ViewModel contract**

- The view controller sends `handle(event:)` for `viewLoaded` and `retryTapped`, and renders `state`.
- The ViewModel uses Observation (`@Observable`). The view controller reads `state` in `updateProperties()`, so UIKit tracks it and updates the screen when it changes.
- `PlacesListViewState` is an enum: `loading`, `loaded`, `empty`, or `error`. Loading, empty, and error are shown with `UIContentUnavailableConfiguration`.
- All formatting (coordinates, hemispheres, VoiceOver text, the fallback name) happens in the ViewModel and `CoordinatesFormatter`. The view controller and the cell contain no logic.

## Composition

Constructor injection, no singletons. `SceneDelegate` creates the window and starts the `AppCoordinator`. `AppDependencies` builds the URL session, the network client, and the locations service, and owns the locations URL. `AppCoordinator.start()` builds the ViewModel and the view controller and installs the root view controller.

In Debug builds, `UITestConfiguration` checks the launch arguments, and `AppDependencies` then uses the mocked service. The mock and the UI test configuration are not part of Release builds.

## Testing

Unit tests cover network response mapping (including decoding), the service's error mapping, coordinate formatting (hemispheres, spoken text, and locale), and the ViewModel's state transitions: a successful load, an empty response, failures, and a failed request followed by a successful retry. Dependencies are replaced with small test doubles, and no test uses the network.

The UI tests cover:

- The places list, the VoiceOver value of a card, the empty state, the offline and server error messages, retry after a failure, and the loading state
- An accessibility audit of every state: the loaded list in light and dark mode, and the empty, error, and loading states. No audit type is excluded

`UIContentUnavailableConfiguration` cannot carry accessibility identifiers, because UIKit builds its labels and button itself. The UI tests therefore find the empty, error, and loading content and the Retry button by their text. They force US English, so the texts and number formats do not depend on the simulator's settings. The cards use the `placesList.cell.<index>` identifiers.

The UI tests mock the locations, but not the map snapshots, which still come from MapKit. No test checks the maps, so the tests also pass offline.

## AI usage

Claude Code (Claude Opus 5.5) was used to assist with implementation, refactoring, tests, and documentation. The `AGENTS.md` file contains the architecture and coding rules used for this project.
