/// A rough continent lookup based on coordinate boxes. It is good enough to pick an icon,
/// not for precise geography: anything outside the boxes, such as oceans or Oceania, is `allContinents`.
nonisolated enum Continent {
    case europe
    case asia
    case africa
    case northAmerica
    case southAmerica
    case allContinents

    static func from(latitude: Double,
                     longitude: Double) -> Continent {
        regions.first { $0.contains(latitude: latitude,
                                    longitude: longitude) }?.continent ?? .allContinents
    }

    private struct Region {
        let continent: Continent
        let latitudes: ClosedRange<Double>
        let longitudes: ClosedRange<Double>

        func contains(latitude: Double,
                      longitude: Double) -> Bool {
            latitudes.contains(latitude) && longitudes.contains(longitude)
        }
    }

    /// Checked in order and the first match wins, so the narrow boxes come before the broad ones they overlap.
    private static let regions = [
        // Mainland South America south of Panama.
        Region(continent: .southAmerica,
               latitudes: -56...7,
               longitudes: -82...(-34)),
        // Venezuela, the Guianas and northern Colombia, east of the Panama border.
        Region(continent: .southAmerica,
               latitudes: 7...12,
               longitudes: -77...(-50)),
        // Central America, the Caribbean, the US, Canada and Alaska.
        Region(continent: .northAmerica,
               latitudes: 7...84,
               longitudes: -170...(-50)),
        // The Algerian and Tunisian coast, which reaches further north than southern Spain.
        Region(continent: .africa,
               latitudes: 35...37.5,
               longitudes: -2...11.5),
        Region(continent: .europe,
               latitudes: 36...72,
               longitudes: -25...40),
        // The Middle East and the Gulf, which the Africa box would otherwise claim.
        Region(continent: .asia,
               latitudes: 22...36,
               longitudes: 34.5...60),
        // Yemen and Oman.
        Region(continent: .asia,
               latitudes: 12...22,
               longitudes: 42.5...60),
        Region(continent: .africa,
               latitudes: -35...37.5,
               longitudes: -18...52),
        // The rest of Asia, including Central Asia and Siberia.
        Region(continent: .asia,
               latitudes: -10...78,
               longitudes: 40...180)
    ]
}
