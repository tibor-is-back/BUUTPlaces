import Foundation
import Synchronization
import Testing
@testable import Places

struct LocationServiceTests {
    private let locationsURL = URL(filePath: "/locations.json")

    @Test
    func successfulFetchReturnsLocations() async throws {
        // Given
        let locations = [LocationDTO(name: "Amsterdam", lat: 52.3547498, long: 4.8339215)]
        let sut = makeSUT(result: .success(LocationResponse(locations: locations)))

        // When
        let result = try await sut.fetchLocations()

        // Then
        #expect(result.count == 1)
        #expect(result[0].name == "Amsterdam")
        #expect(result[0].lat == 52.3547498)
        #expect(result[0].long == 4.8339215)
    }

    @Test
    func emptyResponseReturnsNoLocations() async throws {
        // Given
        let sut = makeSUT(result: .success(LocationResponse(locations: [])))

        // When
        let result = try await sut.fetchLocations()

        // Then
        #expect(result.isEmpty)
    }

    @Test
    func fetchRequestsInjectedURL() async throws {
        // Given
        let networkClient = StubNetworkClient(result: .success(LocationResponse(locations: [])))
        let sut = DefaultLocationsService(networkClient: networkClient,
                                          locationsURL: locationsURL)

        // When
        _ = try await sut.fetchLocations()

        // Then
        #expect(networkClient.requestedURLs == [locationsURL])
    }

    @Test(arguments: [URLError.Code.notConnectedToInternet, .networkConnectionLost, .timedOut])
    func connectivityFailureMapsToOffline(code: URLError.Code) async {
        // Given
        let sut = makeSUT(result: .failure(.transportError(URLError(code))))

        // When
        let error = await #expect(throws: LocationsServiceError.self) {
            try await sut.fetchLocations()
        }

        // Then
        #expect(error == .offline)
    }

    @Test
    func otherTransportFailureMapsToServerError() async {
        // Given
        let sut = makeSUT(result: .failure(.transportError(URLError(.badServerResponse))))

        // When
        let error = await #expect(throws: LocationsServiceError.self) {
            try await sut.fetchLocations()
        }

        // Then
        #expect(error == .serverError)
    }

    @Test
    func cancelledRequestMapsToCancelled() async {
        // Given
        let sut = makeSUT(result: .failure(.cancelled))

        // When
        let error = await #expect(throws: LocationsServiceError.self) {
            try await sut.fetchLocations()
        }

        // Then
        #expect(error == .cancelled)
    }

    @Test(arguments: [NetworkError.invalidResponse, .httpError(500)])
    func invalidServerResponseMapsToServerError(networkError: NetworkError) async {
        // Given
        let sut = makeSUT(result: .failure(networkError))

        // When
        let error = await #expect(throws: LocationsServiceError.self) {
            try await sut.fetchLocations()
        }

        // Then
        #expect(error == .serverError)
    }

    @Test
    func decodingFailureMapsToInvalidData() async {
        // Given
        let decodingError = DecodingError.dataCorrupted(.init(codingPath: [],
                                                              debugDescription: "Invalid JSON"))
        let sut = makeSUT(result: .failure(.decodingError(decodingError)))

        // When
        let error = await #expect(throws: LocationsServiceError.self) {
            try await sut.fetchLocations()
        }

        // Then
        #expect(error == .invalidData)
    }

    private func makeSUT(result: Result<LocationResponse, NetworkError>) -> DefaultLocationsService {
        DefaultLocationsService(networkClient: StubNetworkClient(result: result),
                                locationsURL: locationsURL)
    }
}

private final class StubNetworkClient: NetworkClient {
    private let result: Result<LocationResponse, NetworkError>
    private let recordedURLs = Mutex<[URL]>([])

    var requestedURLs: [URL] {
        recordedURLs.withLock { $0 }
    }

    init(result: Result<LocationResponse, NetworkError>) {
        self.result = result
    }

    @concurrent
    func fetch<T: Decodable & Sendable>(_ request: URLRequest) async throws(NetworkError) -> T {
        if let url = request.url {
            recordedURLs.withLock { $0.append(url) }
        }
        let response = try result.get()
        guard let typedResponse = response as? T else {
            throw .decodingError(DecodingError.typeMismatch(T.self,
                                                            .init(codingPath: [],
                                                                  debugDescription: "Stub only returns LocationResponse")))
        }
        return typedResponse
    }
}
