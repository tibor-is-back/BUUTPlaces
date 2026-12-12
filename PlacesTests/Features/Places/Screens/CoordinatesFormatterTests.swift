import Foundation
import Testing
@testable import Places

struct CoordinatesFormatterTests {
    private let sut = CoordinatesFormatter(locale: Locale(identifier: "en_US_POSIX"))

    @Test
    func northernAndEasternCoordinatesUseNAndE() {
        // Given
        let latitude = 52.3547498
        let longitude = 4.8339215

        // When
        let text = sut.displayText(latitude: latitude,
                                   longitude: longitude)

        // Then
        #expect(text == "52.35° N · 4.83° E")
    }

    @Test
    func southernAndWesternCoordinatesUseSAndWWithoutMinusSign() {
        // Given
        let latitude = -34.6037
        let longitude = -58.3816

        // When
        let text = sut.displayText(latitude: latitude,
                                   longitude: longitude)

        // Then
        #expect(text == "34.60° S · 58.38° W")
    }

    @Test
    func zeroCoordinatesCountAsNorthAndEast() {
        // Given
        let latitude = 0.0
        let longitude = 0.0

        // When
        let text = sut.displayText(latitude: latitude,
                                   longitude: longitude)

        // Then
        #expect(text == "0.00° N · 0.00° E")
    }

    @Test
    func displayTextFollowsTheLocale() {
        // Given
        let sut = CoordinatesFormatter(locale: Locale(identifier: "nl_NL"))

        // When
        let text = sut.displayText(latitude: -3.7495758,
                                   longitude: 40.4380638)

        // Then
        #expect(text == "3,75° S · 40,44° E")
    }

    @Test
    func spokenTextUsesWordsForVoiceOver() {
        // Given
        let latitude = -34.6037
        let longitude = 4.8339215

        // When
        let text = sut.spokenText(latitude: latitude,
                                  longitude: longitude)

        // Then
        #expect(text == "Latitude 34.60 degrees south, longitude 4.83 degrees east")
    }
}
