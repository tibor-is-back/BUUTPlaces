#if DEBUG
import Foundation
import Synchronization

/// A `LocationsService` with a fixed behaviour, for previews and UI tests. It is not part of release builds.
nonisolated final class MockLocationsService: LocationsService {
    enum Behavior: Sendable {
        case success([LocationDTO])
        case failure(LocationsServiceError)
        /// Fails the first fetch and succeeds after that, so Retry can be tested.
        case failureThenSuccess(LocationsServiceError, [LocationDTO])
        /// Never finishes, so the screen stays on its loading state.
        case loading
    }

    private let behavior: Behavior
    private let fetchCount = Mutex(0)

    init(behavior: Behavior) {
        self.behavior = behavior
    }

    @concurrent
    func fetchLocations() async throws(LocationsServiceError) -> [LocationDTO] {
        let fetchNumber = fetchCount.withLock { count in
            count += 1
            return count
        }

        switch behavior {
        case .success(let locations):
            return locations
        case .failure(let error):
            throw error
        case .failureThenSuccess(let error, let locations):
            if fetchNumber == 1 {
                throw error
            }
            return locations
        case .loading:
            // Waits long enough to stay on the loading state; cancellation ends it early.
            try? await Task.sleep(for: .seconds(3600))
            throw .cancelled
        }
    }
}
#endif
