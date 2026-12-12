#if DEBUG
import UIKit

/// Sample data for previews; UI tests use the same locations.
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

    static func makePlacesList(behavior: MockLocationsService.Behavior) -> UIViewController {
        let viewModel = PlacesListViewModel(locationsService: MockLocationsService(behavior: behavior),
                                            locale: .autoupdatingCurrent)
        return UINavigationController(rootViewController: PlacesListViewController(viewModel: viewModel))
    }
}
#endif
