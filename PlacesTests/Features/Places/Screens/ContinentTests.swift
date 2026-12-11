import Testing
@testable import Places

struct ContinentTests {
    struct City: CustomTestStringConvertible {
        let name: String
        let latitude: Double
        let longitude: Double

        var testDescription: String { name }
    }

    // Venezuela, the Guianas and northern Colombia used to map to North America.
    static let southAmericanCities = [
        City(name: "Caracas", latitude: 10.4806, longitude: -66.9036),
        City(name: "Barranquilla", latitude: 10.9685, longitude: -74.7813),
        City(name: "Georgetown", latitude: 6.8013, longitude: -58.1551),
        City(name: "Paramaribo", latitude: 5.852, longitude: -55.2038),
        City(name: "Bogotá", latitude: 4.711, longitude: -74.0721),
        City(name: "Quito", latitude: -0.1807, longitude: -78.4678),
        City(name: "Lima", latitude: -12.0464, longitude: -77.0428),
        City(name: "Recife", latitude: -8.0476, longitude: -34.877),
        City(name: "São Paulo", latitude: -23.5505, longitude: -46.6333),
        City(name: "Santiago", latitude: -33.4489, longitude: -70.6693),
        City(name: "Buenos Aires", latitude: -34.6037, longitude: -58.3816),
        City(name: "Ushuaia", latitude: -54.8019, longitude: -68.303)
    ]

    // The southern US, Mexico and Central America used to map to allContinents.
    static let northAmericanCities = [
        City(name: "New York", latitude: 40.7128, longitude: -74.006),
        City(name: "Los Angeles", latitude: 34.0522, longitude: -118.2437),
        City(name: "Houston", latitude: 29.7604, longitude: -95.3698),
        City(name: "Mexico City", latitude: 19.4326, longitude: -99.1332),
        City(name: "San José", latitude: 9.9281, longitude: -84.0907),
        City(name: "Panama City", latitude: 8.9824, longitude: -79.5199),
        City(name: "Havana", latitude: 23.1136, longitude: -82.3666),
        City(name: "Anchorage", latitude: 61.2181, longitude: -149.9003)
    ]

    static let europeanCities = [
        City(name: "Amsterdam", latitude: 52.3547498, longitude: 4.8339215),
        City(name: "Copenhagen", latitude: 55.6713442, longitude: 12.523785),
        City(name: "Madrid", latitude: 40.4380638, longitude: -3.7495758),
        City(name: "Málaga", latitude: 36.7213, longitude: -4.4214),
        City(name: "Athens", latitude: 37.9838, longitude: 23.7275),
        City(name: "Moscow", latitude: 55.7558, longitude: 37.6173),
        City(name: "Reykjavík", latitude: 64.1466, longitude: -21.9426)
    ]

    // Algiers and Tunis used to map to Europe.
    static let africanCities = [
        City(name: "Lagos", latitude: 6.5244, longitude: 3.3792),
        City(name: "Cairo", latitude: 30.0444, longitude: 31.2357),
        City(name: "Algiers", latitude: 36.7538, longitude: 3.0588),
        City(name: "Tunis", latitude: 36.8065, longitude: 10.1815),
        City(name: "Dakar", latitude: 14.7167, longitude: -17.4677),
        City(name: "Nairobi", latitude: -1.2921, longitude: 36.8219),
        City(name: "Mogadishu", latitude: 2.0469, longitude: 45.3182),
        City(name: "Antananarivo", latitude: -18.8792, longitude: 47.5079),
        City(name: "Cape Town", latitude: -33.9249, longitude: 18.4241)
    ]

    // Central Asia, Iran and the Gulf used to map to allContinents, and Riyadh and Baghdad to Africa.
    static let asianCities = [
        City(name: "Tokyo", latitude: 35.6762, longitude: 139.6503),
        City(name: "Mumbai", latitude: 19.0823998, longitude: 72.8111468),
        City(name: "Jakarta", latitude: -6.2088, longitude: 106.8456),
        City(name: "Bishkek", latitude: 42.8746, longitude: 74.5698),
        City(name: "Tashkent", latitude: 41.2995, longitude: 69.2401),
        City(name: "Kabul", latitude: 34.5553, longitude: 69.2075),
        City(name: "Tehran", latitude: 35.6892, longitude: 51.389),
        City(name: "Baghdad", latitude: 33.3152, longitude: 44.3661),
        City(name: "Riyadh", latitude: 24.7136, longitude: 46.6753),
        City(name: "Dubai", latitude: 25.2048, longitude: 55.2708),
        City(name: "Sanaa", latitude: 15.3694, longitude: 44.191),
        City(name: "Yekaterinburg", latitude: 56.8389, longitude: 60.6057)
    ]

    static let placesOutsideTheContinentBoxes = [
        City(name: "Central Pacific", latitude: 0, longitude: -160),
        City(name: "Sydney", latitude: -33.8688, longitude: 151.2093)
    ]

    @Test(arguments: southAmericanCities)
    func southAmericanCityMapsToSouthAmerica(city: City) {
        // Given: the city's coordinates, passed in as the test argument
        // When
        let continent = Continent.from(latitude: city.latitude,
                                       longitude: city.longitude)

        // Then
        #expect(continent == .southAmerica)
    }

    @Test(arguments: northAmericanCities)
    func northAmericanCityMapsToNorthAmerica(city: City) {
        // Given: the city's coordinates, passed in as the test argument
        // When
        let continent = Continent.from(latitude: city.latitude,
                                       longitude: city.longitude)

        // Then
        #expect(continent == .northAmerica)
    }

    @Test(arguments: europeanCities)
    func europeanCityMapsToEurope(city: City) {
        // Given: the city's coordinates, passed in as the test argument
        // When
        let continent = Continent.from(latitude: city.latitude,
                                       longitude: city.longitude)

        // Then
        #expect(continent == .europe)
    }

    @Test(arguments: africanCities)
    func africanCityMapsToAfrica(city: City) {
        // Given: the city's coordinates, passed in as the test argument
        // When
        let continent = Continent.from(latitude: city.latitude,
                                       longitude: city.longitude)

        // Then
        #expect(continent == .africa)
    }

    @Test(arguments: asianCities)
    func asianCityMapsToAsia(city: City) {
        // Given: the city's coordinates, passed in as the test argument
        // When
        let continent = Continent.from(latitude: city.latitude,
                                       longitude: city.longitude)

        // Then
        #expect(continent == .asia)
    }

    @Test(arguments: placesOutsideTheContinentBoxes)
    func placeOutsideTheBoxesMapsToAllContinents(city: City) {
        // Given: the city's coordinates, passed in as the test argument
        // When
        let continent = Continent.from(latitude: city.latitude,
                                       longitude: city.longitude)

        // Then
        #expect(continent == .allContinents)
    }
}
