import Foundation

/// Formats a coordinate pair as "52.35° N · 4.83° E" for display, and as words for VoiceOver.
nonisolated struct CoordinatesFormatter {
    let locale: Locale

    func displayText(latitude: Double,
                     longitude: Double) -> String {
        let latitudeText = latitude >= 0
            ? String(format: String(localized: "places.list.item.latitude.north"), format(latitude))
            : String(format: String(localized: "places.list.item.latitude.south"), format(latitude))
        let longitudeText = longitude >= 0
            ? String(format: String(localized: "places.list.item.longitude.east"), format(longitude))
            : String(format: String(localized: "places.list.item.longitude.west"), format(longitude))
        return String(format: String(localized: "places.list.item.coordinates"),
                      latitudeText,
                      longitudeText)
    }

    func spokenText(latitude: Double,
                    longitude: Double) -> String {
        let latitudeText = latitude >= 0
            ? String(format: String(localized: "places.list.item.accessibility.north"), format(latitude))
            : String(format: String(localized: "places.list.item.accessibility.south"), format(latitude))
        let longitudeText = longitude >= 0
            ? String(format: String(localized: "places.list.item.accessibility.east"), format(longitude))
            : String(format: String(localized: "places.list.item.accessibility.west"), format(longitude))
        return String(format: String(localized: "places.list.item.accessibilityValue"),
                      latitudeText,
                      longitudeText)
    }

    // The hemisphere letter carries the sign, so only the magnitude is shown.
    private func format(_ coordinate: Double) -> String {
        abs(coordinate).formatted(.number
            .precision(.fractionLength(2))
            .locale(locale))
    }
}
