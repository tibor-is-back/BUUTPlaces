import Foundation

nonisolated struct NetworkResponseMapper: Sendable {
    func decode<T: Decodable>(_ data: Data,
                              response: URLResponse) throws(NetworkError) -> T {
        guard let httpResponse = response as? HTTPURLResponse else {
            throw .invalidResponse
        }

        guard 200..<300 ~= httpResponse.statusCode else {
            throw .httpError(httpResponse.statusCode)
        }

        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw .decodingError(error)
        }
    }

    func mapError(_ error: any Error) -> NetworkError {
        switch error {
        case let urlError as URLError where urlError.code == .cancelled:
            .cancelled
        case let urlError as URLError:
            .transportError(urlError)
        case is CancellationError:
            .cancelled
        default:
            .transportError(URLError(.unknown))
        }
    }
}
