import Foundation
import Observation

@Observable
final class PlacesListViewModel {
    private(set) var state: PlacesListViewState = .loading

    private let locationsService: LocationsService
    private let locale: Locale
    private var isLoading = false

    init(locationsService: LocationsService,
         locale: Locale) {
        self.locationsService = locationsService
        self.locale = locale
    }

    func handle(event: PlacesListViewEvent) async {
        switch event {
        case .viewLoaded, .retryTapped:
            await loadPlaces()
        }
    }

    private func loadPlaces() async {
        // A second tap on Retry while a request is running must not start another one.
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }

        state = .loading

        do {
            let locations = try await locationsService.fetchLocations()
            state = locations.isEmpty ? .empty : .loaded(locations.map(makeItem))
        } catch .cancelled {
            // Only happens when the screen is going away, so there is nothing to show.
            return
        } catch .offline {
            state = .error(String(localized: "places.list.error.offline"))
        } catch {
            state = .error(String(localized: "places.list.error.generic"))
        }
    }

    private func makeItem(from location: LocationDTO) -> PlacesListItemViewData {
        PlacesListItemViewData(name: location.name ?? String(localized: "places.list.item.unknownName"),
                               coordinates: "\(format(location.lat)), \(format(location.long))",
                               continent: Continent.from(latitude: location.lat,
                                                         longitude: location.long))
    }

    private func format(_ coordinate: Double) -> String {
        coordinate.formatted(.number
            .precision(.fractionLength(4))
            .locale(locale))
    }
}
