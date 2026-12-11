import Foundation
import Testing
@testable import Places

struct NetworkResponseMapperTests {
    private let sut = NetworkResponseMapper()
    private let url = URL(filePath: "/locations.json")

    @Test
    func successfulResponseDecodesBody() throws {
        // Given
        let response = httpResponse(statusCode: 200)

        // When
        let decoded: LocationResponse = try sut.decode(LocationsJSONFixtures.namedAndUnnamedLocations,
                                                       response: response)

        // Then
        #expect(decoded.locations.count == 3)
        #expect(decoded.locations[0].name == "Amsterdam")
    }

    @Test(arguments: [404, 500])
    func unsuccessfulStatusCodeMapsToHTTPError(statusCode: Int) {
        // Given
        let response = httpResponse(statusCode: statusCode)

        // When
        let error = #expect(throws: NetworkError.self) {
            let _: LocationResponse = try sut.decode(LocationsJSONFixtures.emptyLocations,
                                                     response: response)
        }

        // Then
        guard case .httpError(let receivedStatusCode) = error else {
            Issue.record("Expected httpError, got \(String(describing: error))")
            return
        }
        #expect(receivedStatusCode == statusCode)
    }

    @Test
    func nonHTTPResponseMapsToInvalidResponse() {
        // Given
        let response = URLResponse(url: url,
                                   mimeType: nil,
                                   expectedContentLength: 0,
                                   textEncodingName: nil)

        // When
        let error = #expect(throws: NetworkError.self) {
            let _: LocationResponse = try sut.decode(LocationsJSONFixtures.emptyLocations,
                                                     response: response)
        }

        // Then
        guard case .invalidResponse = error else {
            Issue.record("Expected invalidResponse, got \(String(describing: error))")
            return
        }
    }

    @Test
    func malformedBodyMapsToDecodingError() {
        // Given
        let response = httpResponse(statusCode: 200)

        // When
        let error = #expect(throws: NetworkError.self) {
            let _: LocationResponse = try sut.decode(LocationsJSONFixtures.locationMissingLongitude,
                                                     response: response)
        }

        // Then
        guard case .decodingError = error else {
            Issue.record("Expected decodingError, got \(String(describing: error))")
            return
        }
    }

    @Test
    func cancelledURLErrorMapsToCancelled() {
        // Given
        let error = URLError(.cancelled)

        // When
        let mappedError = sut.mapError(error)

        // Then
        guard case .cancelled = mappedError else {
            Issue.record("Expected cancelled, got \(mappedError)")
            return
        }
    }

    @Test
    func cancellationErrorMapsToCancelled() {
        // Given
        let error = CancellationError()

        // When
        let mappedError = sut.mapError(error)

        // Then
        guard case .cancelled = mappedError else {
            Issue.record("Expected cancelled, got \(mappedError)")
            return
        }
    }

    @Test
    func urlErrorMapsToTransportError() {
        // Given
        let error = URLError(.notConnectedToInternet)

        // When
        let mappedError = sut.mapError(error)

        // Then
        guard case .transportError(let urlError) = mappedError else {
            Issue.record("Expected transportError, got \(mappedError)")
            return
        }
        #expect(urlError.code == .notConnectedToInternet)
    }

    @Test
    func unknownErrorMapsToUnknownTransportError() {
        // Given
        let error = DecodingError.dataCorrupted(.init(codingPath: [],
                                                      debugDescription: "Unexpected"))

        // When
        let mappedError = sut.mapError(error)

        // Then
        guard case .transportError(let urlError) = mappedError else {
            Issue.record("Expected transportError, got \(mappedError)")
            return
        }
        #expect(urlError.code == .unknown)
    }

    private func httpResponse(statusCode: Int) -> HTTPURLResponse {
        // HTTPURLResponse only returns nil for invalid header values; none are passed here.
        HTTPURLResponse(url: url,
                        statusCode: statusCode,
                        httpVersion: nil,
                        headerFields: nil)!
    }
}
