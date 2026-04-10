import Foundation

/// Defines the small cache rules used by Ripple's forecast repository.
nonisolated struct ForecastCachePolicy: Sendable, Equatable {
    /// Fresh cache entries are reused for this many seconds before a remote refresh is attempted.
    let freshnessInterval: TimeInterval
    let sourceMarker: String

    static let standard = ForecastCachePolicy(
        freshnessInterval: 30 * 60,
        sourceMarker: "neso:v1:regional-postcode-fw48h"
    )

    /// Returns `true` when the cache entry is still fresh enough to reuse without a remote call.
    func isFresh(fetchedAt: Date, now: Date) -> Bool {
        fetchedAt.addingTimeInterval(freshnessInterval) > now
    }
}
