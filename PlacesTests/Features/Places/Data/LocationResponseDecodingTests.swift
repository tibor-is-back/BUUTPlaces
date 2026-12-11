import Foundation
import Testing
@testable import Places

struct LocationResponseDecodingTests {
    @Test
    func responseDecodesAllLocations() throws {
        // Given
        let data = LocationsJSONFixtures.namedAndUnnamedLocations

        // When
        let response = try JSONDecoder().decode(LocationResponse.self, from: data)

        // Then
        #expect(response.locations.count == 3)
        #expect(response.locations[0].name == "Amsterdam")
        #expect(response.locations[0].lat == 52.3547498)
        #expect(response.locations[0].long == 4.8339215)
    }

    @Test
    func locationWithoutNameDecodesWithNilName() throws {
        // Given
        let data = LocationsJSONFixtures.namedAndUnnamedLocations

        // When
        let response = try JSONDecoder().decode(LocationResponse.self, from: data)

        // Then
        let unnamedLocation = try #require(response.locations.last)
        #expect(unnamedLocation.name == nil)
        #expect(unnamedLocation.lat == 40.4380638)
        #expect(unnamedLocation.long == -3.7495758)
    }

    @Test
    func emptyResponseDecodesToNoLocations() throws {
        // Given
        let data = LocationsJSONFixtures.emptyLocations

        // When
        let response = try JSONDecoder().decode(LocationResponse.self, from: data)

        // Then
        #expect(response.locations.isEmpty)
    }

    @Test
    func locationMissingCoordinateFailsToDecode() {
        // Given
        let data = LocationsJSONFixtures.locationMissingLongitude

        // When
        let error = #expect(throws: DecodingError.self) {
            try JSONDecoder().decode(LocationResponse.self, from: data)
        }

        // Then
        #expect(error != nil)
    }
}
