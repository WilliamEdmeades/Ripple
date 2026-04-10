import Foundation

/// A normalized forecast slot stored inside the cache payload.
nonisolated struct CachedForecastSlot: Codable, Hashable, Sendable {
    let from: Date
    let to: Date
    let forecastIntensity: Int
    let regionName: String
    let regionID: Int?
    let indexLabel: String?

    init(
        from: Date,
        to: Date,
        forecastIntensity: Int,
        regionName: String,
        regionID: Int?,
        indexLabel: String?
    ) {
        self.from = from
        self.to = to
        self.forecastIntensity = forecastIntensity
        self.regionName = regionName
        self.regionID = regionID
        self.indexLabel = indexLabel
    }

    init(slot: CarbonForecastSlot) {
        self.init(
            from: slot.from,
            to: slot.to,
            forecastIntensity: slot.forecastIntensity,
            regionName: slot.regionName,
            regionID: slot.regionID,
            indexLabel: slot.indexLabel
        )
    }

    var domainValue: CarbonForecastSlot {
        CarbonForecastSlot(
            from: from,
            to: to,
            forecastIntensity: forecastIntensity,
            regionName: regionName,
            regionID: regionID,
            indexLabel: indexLabel
        )
    }
}
