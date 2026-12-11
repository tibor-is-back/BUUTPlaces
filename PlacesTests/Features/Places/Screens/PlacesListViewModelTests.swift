import Foundation
import Testing
@testable import Places

@MainActor
struct PlacesListViewModelTests {
    private let amsterdam = LocationDTO(name: "Amsterdam",
                                        lat: 52.3547498,
                                        long: 4.8339215)

    @Test
    func newViewModelStartsLoading() {
        // Given
        let service = StubLocationsService(results: [])

        // When
        let sut = makeSUT(service: service)

        // Then
        #expect(sut.state == .loading)
        #expect(service.fetchCount == 0)
    }

    @Test
    func loadWithLocationsShowsMappedRows() async {
        // Given
        let unnamedLocation = LocationDTO(name: nil,
                                          lat: 19.0823998,
                                          long: 72.8111468)
        let service = StubLocationsService(results: [.success([amsterdam, unnamedLocation])])
        let sut = makeSUT(service: service)

        // When
        await sut.handle(event: .viewLoaded)

        // Then
        #expect(sut.state == .loaded([
            PlacesListItemViewData(name: "Amsterdam",
                                   coordinates: "52.3547, 4.8339",
                                   continent: .europe),
            PlacesListItemViewData(name: String(localized: "places.list.item.unknownName"),
                                   coordinates: "19.0824, 72.8111",
                                   continent: .asia)
        ]))
        #expect(service.fetchCount == 1)
    }

    @Test
    func coordinatesFollowTheInjectedLocale() async {
        // Given
        let service = StubLocationsService(results: [.success([amsterdam])])
        let sut = makeSUT(service: service,
                          locale: Locale(identifier: "nl_NL"))

        // When
        await sut.handle(event: .viewLoaded)

        // Then
        #expect(sut.state == .loaded([PlacesListItemViewData(name: "Amsterdam",
                                                             coordinates: "52,3547, 4,8339",
                                                             continent: .europe)]))
    }

    @Test
    func loadWithEmptyResponseShowsEmpty() async {
        // Given
        let service = StubLocationsService(results: [.success([])])
        let sut = makeSUT(service: service)

        // When
        await sut.handle(event: .viewLoaded)

        // Then
        #expect(sut.state == .empty)
    }

    @Test
    func offlineFailureShowsOfflineMessage() async {
        // Given
        let service = StubLocationsService(results: [.failure(.offline)])
        let sut = makeSUT(service: service)

        // When
        await sut.handle(event: .viewLoaded)

        // Then
        #expect(sut.state == .error(String(localized: "places.list.error.offline")))
    }

    @Test(arguments: [LocationsServiceError.serverError, .invalidData])
    func otherFailureShowsGenericMessage(error: LocationsServiceError) async {
        // Given
        let service = StubLocationsService(results: [.failure(error)])
        let sut = makeSUT(service: service)

        // When
        await sut.handle(event: .viewLoaded)

        // Then
        #expect(sut.state == .error(String(localized: "places.list.error.generic")))
    }

    @Test
    func cancelledLoadDoesNotShowError() async {
        // Given
        let service = StubLocationsService(results: [.failure(.cancelled)])
        let sut = makeSUT(service: service)

        // When
        await sut.handle(event: .viewLoaded)

        // Then
        #expect(sut.state == .loading)
    }

    @Test
    func retryAfterFailureShowsLocations() async {
        // Given
        let service = StubLocationsService(results: [.failure(.serverError), .success([amsterdam])])
        let sut = makeSUT(service: service)
        await sut.handle(event: .viewLoaded)

        // When
        await sut.handle(event: .retryTapped)

        // Then
        #expect(sut.state == .loaded([PlacesListItemViewData(name: "Amsterdam",
                                                             coordinates: "52.3547, 4.8339",
                                                             continent: .europe)]))
        #expect(service.fetchCount == 2)
    }

    @Test
    func retryShowsLoadingUntilResponseArrives() async {
        // Given
        let service = SuspendingLocationsService()
        let sut = makeSUT(service: service)
        let initialLoad = Task { await sut.handle(event: .viewLoaded) }
        await service.waitUntilFetchStarts()
        service.complete(with: .failure(.offline))
        await initialLoad.value

        // When
        let retry = Task { await sut.handle(event: .retryTapped) }
        await service.waitUntilFetchStarts()

        // Then
        #expect(sut.state == .loading)
        service.complete(with: .success([amsterdam]))
        await retry.value
        #expect(sut.state == .loaded([PlacesListItemViewData(name: "Amsterdam",
                                                             coordinates: "52.3547, 4.8339",
                                                             continent: .europe)]))
    }

    @Test
    func retryWhileLoadingDoesNotStartAnotherFetch() async {
        // Given
        let service = SuspendingLocationsService()
        let sut = makeSUT(service: service)
        let initialLoad = Task { await sut.handle(event: .viewLoaded) }
        await service.waitUntilFetchStarts()

        // When
        await sut.handle(event: .retryTapped)

        // Then
        #expect(service.fetchCount == 1)
        service.complete(with: .success([amsterdam]))
        await initialLoad.value
        #expect(service.fetchCount == 1)
    }

    private func makeSUT(service: LocationsService,
                         locale: Locale = Locale(identifier: "en_US_POSIX")) -> PlacesListViewModel {
        PlacesListViewModel(locationsService: service,
                            locale: locale)
    }
}
