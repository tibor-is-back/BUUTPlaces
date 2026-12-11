import Synchronization
@testable import Places

/// Keeps each fetch open until the test completes it, so tests can observe the state mid-request.
final class SuspendingLocationsService: LocationsService {
    private let started = AsyncStream<Void>.makeStream()
    private let results = AsyncStream<Result<[LocationDTO], LocationsServiceError>>.makeStream()
    private let fetches = Mutex(0)

    var fetchCount: Int {
        fetches.withLock { $0 }
    }

    @concurrent
    func fetchLocations() async throws(LocationsServiceError) -> [LocationDTO] {
        fetches.withLock { $0 += 1 }
        started.continuation.yield()
        var iterator = results.stream.makeAsyncIterator()
        guard let result = await iterator.next() else {
            throw .cancelled
        }
        return try result.get()
    }

    /// Suspends until a fetch has started.
    func waitUntilFetchStarts() async {
        var iterator = started.stream.makeAsyncIterator()
        _ = await iterator.next()
    }

    func complete(with result: Result<[LocationDTO], LocationsServiceError>) {
        results.continuation.yield(result)
    }
}
