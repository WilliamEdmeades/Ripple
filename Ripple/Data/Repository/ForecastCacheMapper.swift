import Foundation

/// Maps cached forecast payloads to and from normalized domain slots.
nonisolated struct ForecastCacheMapper {
    func domainSlots(from cache: ForecastCache, startingAt startDate: Date) throws -> [CarbonForecastSlot] {
        let decodedSlots = try cache.decodedSlots().map(\.domainValue)
        return normalizedSlots(from: decodedSlots, startingAt: startDate)
    }

    func cachedSlots(from slots: [CarbonForecastSlot]) -> [CachedForecastSlot] {
        slots.map { slot in
            CachedForecastSlot(
                from: slot.from,
                to: slot.to,
                forecastIntensity: slot.forecastIntensity,
                regionName: slot.regionName,
                regionID: slot.regionID,
                indexLabel: slot.indexLabel
            )
        }
    }

    func normalizedSlots(from slots: [CarbonForecastSlot], startingAt startDate: Date) -> [CarbonForecastSlot] {
        slots
            .filter { $0.to > startDate }
            .sorted { lhs, rhs in
                if lhs.from == rhs.from {
                    return lhs.forecastIntensity < rhs.forecastIntensity
                }

                return lhs.from < rhs.from
            }
    }
}
