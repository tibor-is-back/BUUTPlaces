#if DEBUG
import UIKit

enum PlacesPreviewData {
    static let locations = [
        LocationDTO(name: "Amsterdam",
                    lat: 52.3547498,
                    long: 4.8339215),
        LocationDTO(name: "Mumbai",
                    lat: 19.0823998,
                    long: 72.8111468),
        LocationDTO(name: "Copenhagen",
                    lat: 55.6713442,
                    long: 12.523785),
        LocationDTO(name: nil,
                    lat: 40.4380638,
                    long: -3.7495758)
    ]

    static func makePlacesList(behavior: PreviewLocationsService.Behavior) -> UIViewController {
        let viewModel = PlacesListViewModel(locationsService: PreviewLocationsService(behavior: behavior),
                                            locale: .autoupdatingCurrent)
        return UINavigationController(rootViewController: PlacesListViewController(viewModel: viewModel))
    }
}

nonisolated struct PreviewLocationsService: LocationsService {
    enum Behavior {
        case success([LocationDTO])
        case failure(LocationsServiceError)
        case loading
    }

    let behavior: Behavior

    @concurrent
    func fetchLocations() async throws(LocationsServiceError) -> [LocationDTO] {
        switch behavior {
        case .success(let locations):
            return locations
        case .failure(let error):
            throw error
        case .loading:
            // Waits long enough to keep the preview on the loading state; cancellation ends it early.
            try? await Task.sleep(for: .seconds(3600))
            throw .cancelled
        }
    }
}
#endif
