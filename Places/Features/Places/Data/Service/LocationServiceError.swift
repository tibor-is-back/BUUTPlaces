nonisolated enum LocationsServiceError: Error, Equatable, Sendable {
    case cancelled
    case offline
    case serverError
    case invalidData
}
