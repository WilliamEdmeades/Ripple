import Foundation

/// The forecast availability states returned by the repository layer.
nonisolated enum ForecastRepositoryResult: Sendable, Equatable {
    case fresh(ForecastSnapshot)
    case cached(ForecastSnapshot)
    case staleFallback(ForecastSnapshot, underlyingErrorDescription: String)
    case failure(ForecastRepositoryFailure)
}
