import Foundation
import SwiftData

/// A stored forecast payload keyed by outward postcode.
@Model
final class ForecastCache {
    @Attribute(.unique) var id: UUID
    var postcode: String
    var fetchedAt: Date
    /// A simple source and schema marker for the cached payload, such as `neso:v1`.
    var sourceMarker: String
    /// JSON-encoded `[CachedForecastSlot]` payload used by repositories and widgets.
    var slotsPayload: Data

    init(
        id: UUID = UUID(),
        postcode: String,
        fetchedAt: Date = .now,
        sourceMarker: String,
        slotsPayload: Data = Data()
    ) {
        self.id = id
        self.postcode = postcode
        self.fetchedAt = fetchedAt
        self.sourceMarker = sourceMarker
        self.slotsPayload = slotsPayload
    }

    /// Decodes the stored cache payload into normalized forecast slots.
    nonisolated func decodedSlots() throws -> [CachedForecastSlot] {
        guard slotsPayload.isEmpty == false else {
            return []
        }

        return try JSONDecoder().decode([CachedForecastSlot].self, from: slotsPayload)
    }

    /// Replaces the stored cache payload with normalized forecast slots.
    nonisolated func replaceSlots(with slots: [CachedForecastSlot]) throws {
        slotsPayload = try JSONEncoder().encode(slots)
    }
}
