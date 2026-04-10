import Foundation

/// A small UI-facing state model for forecast loading screens.
nonisolated enum ForecastLoadState: Sendable, Equatable {
    case loading
    case success(ForecastSnapshot, source: ForecastSuccessSource)
    case staleSuccess(ForecastSnapshot, underlyingErrorDescription: String)
    case empty
    case failure(ForecastRepositoryFailure)
}

/// The non-stale success sources surfaced to the UI.
nonisolated enum ForecastSuccessSource: Sendable, Equatable {
    case fresh
    case cached
}

extension ForecastRepositoryResult {
    var loadState: ForecastLoadState {
        switch self {
        case let .fresh(snapshot):
            snapshot.slots.isEmpty ? .empty : .success(snapshot, source: .fresh)
        case let .cached(snapshot):
            snapshot.slots.isEmpty ? .empty : .success(snapshot, source: .cached)
        case let .staleFallback(snapshot, underlyingErrorDescription):
            snapshot.slots.isEmpty
                ? .empty
                : .staleSuccess(snapshot, underlyingErrorDescription: underlyingErrorDescription)
        case let .failure(error):
            .failure(error)
        }
    }
}
