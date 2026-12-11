import Foundation

nonisolated protocol NetworkClient: Sendable {
    @concurrent
    func fetch<T: Decodable & Sendable>(_ request: URLRequest) async throws(NetworkError) -> T
}

nonisolated final class URLSessionNetworkClient: NetworkClient, Sendable {
    private let session: URLSession
    private let mapper = NetworkResponseMapper()

    init(session: URLSession) {
        self.session = session
    }

    @concurrent
    func fetch<T: Decodable & Sendable>(_ request: URLRequest) async throws(NetworkError) -> T {
        let data: Data
        let response: URLResponse

        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw mapper.mapError(error)
        }

        return try mapper.decode(data, response: response)
    }
}
