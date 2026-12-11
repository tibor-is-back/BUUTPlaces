import Foundation
import Observation

@Observable
final class PlacesListViewModel {
    private(set) var state: PlacesListViewState = .loading

    private let locationsService: LocationsService

    init(locationsService: LocationsService) {
        self.locationsService = locationsService
    }

    func handle(event: PlacesListViewEvent) async {
        switch event {
        case .appeared, .retryTapped:
            await loadPlaces()
        }
    }

    private func loadPlaces() async {
        state = .loading

        do {
            let locations = try await locationsService.fetchLocations()
            state = locations.isEmpty ? .empty : .loaded(locations.map(makeItem))
        } catch .cancelled {
            // The screen went away or a new load replaced this one; keep the current state.
            return
        } catch .offline {
            state = .error(String(localized: "places.list.error.offline"))
        } catch {
            state = .error(String(localized: "places.list.error.generic"))
        }
    }

    private func makeItem(from location: LocationDTO) -> PlacesListItemViewData {
        PlacesListItemViewData(name: location.name ?? String(localized: "places.list.item.unknownName"),
                               coordinates: "\(location.lat), \(location.long)")
    }
}
