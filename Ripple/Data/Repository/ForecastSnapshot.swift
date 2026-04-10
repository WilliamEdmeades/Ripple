import Foundation

/// A normalized forecast payload returned by the repository layer.
nonisolated struct ForecastSnapshot: Sendable, Hashable {
    let outwardPostcode: String
    let fetchedAt: Date
    let sourceMarker: String
    let slots: [CarbonForecastSlot]
}
