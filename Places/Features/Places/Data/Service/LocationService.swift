import Foundation

nonisolated protocol LocationsService: Sendable {
    @concurrent
    func fetchLocations() async throws(LocationsServiceError) -> [LocationDTO]
}

nonisolated final class DefaultLocationsService: LocationsService, Sendable {
    private let networkClient: NetworkClient
    private let locationsURL: URL

    init(networkClient: NetworkClient,
         locationsURL: URL) {
        self.networkClient = networkClient
        self.locationsURL = locationsURL
    }

    @concurrent
    func fetchLocations() async throws(LocationsServiceError) -> [LocationDTO] {
        do {
            let response: LocationResponse = try await networkClient.fetch(URLRequest(url: locationsURL))
            return response.locations
        } catch {
            throw mapNetworkError(error)
        }
    }

    private func mapNetworkError(_ error: NetworkError) -> LocationsServiceError {
        switch error {
        case .cancelled:
            return .cancelled
        case .transportError(let urlError):
            switch urlError.code {
            case .notConnectedToInternet, .networkConnectionLost, .timedOut:
                return .offline
            default:
                return .serverError
            }
        case .invalidResponse, .httpError:
            return .serverError
        case .decodingError:
            return .invalidData
        }
    }
}
