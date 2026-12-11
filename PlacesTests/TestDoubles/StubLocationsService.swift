import Synchronization
@testable import Places

/// Returns the queued results in order, one per fetch, and counts the fetches.
final class StubLocationsService: LocationsService {
    private let results: Mutex<[Result<[LocationDTO], LocationsServiceError>]>
    private let fetches = Mutex(0)

    var fetchCount: Int {
        fetches.withLock { $0 }
    }

    init(results: [Result<[LocationDTO], LocationsServiceError>]) {
        self.results = Mutex(results)
    }

    @concurrent
    func fetchLocations() async throws(LocationsServiceError) -> [LocationDTO] {
        fetches.withLock { $0 += 1 }
        let result = results.withLock { results in
            results.isEmpty ? .failure(.serverError) : results.removeFirst()
        }
        return try result.get()
    }
}
