import Foundation

final class AppDependencies {
    let locationsService: LocationsService

    init() {
        #if DEBUG
        if let mockedService = UITestConfiguration.makeLocationsService() {
            locationsService = mockedService
            return
        }
        #endif

        // The URL is a compile-time constant that is known to be valid.
        let locationsURL = URL(string: "https://raw.githubusercontent.com/abnamrocoesd/assignment-ios/main/locations.json")!
        let networkClient = URLSessionNetworkClient(session: URLSession(configuration: .default))
        locationsService = DefaultLocationsService(networkClient: networkClient,
                                                   locationsURL: locationsURL)
    }
}
