import Foundation

nonisolated enum NetworkError: Error {
    case cancelled
    case invalidResponse
    case httpError(Int)
    case decodingError(Error)
    case transportError(URLError)
}
