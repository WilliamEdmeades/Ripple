import Foundation

/// Maps decoded NESO response objects into Ripple domain forecast slots.
struct CarbonForecastMapper {
    func mapForecast(_ response: CarbonForecastResponseDTO) throws -> [CarbonForecastSlot] {
        try map(region: response.data)
    }

    func mapCurrentSlot(_ response: CarbonCurrentRegionalResponseDTO) throws -> CarbonForecastSlot {
        guard let region = response.data.first else {
            throw CarbonAPIError.emptyForecast
        }

        guard let firstSlot = try map(region: region).first else {
            throw CarbonAPIError.emptyForecast
        }

        return firstSlot
    }

    private func map(region: CarbonRegionalDataDTO) throws -> [CarbonForecastSlot] {
        guard region.slots.isEmpty == false else {
            throw CarbonAPIError.emptyForecast
        }

        let resolvedRegionName = try resolvedRegionName(for: region)
        var mappedSlots: [CarbonForecastSlot] = []
        mappedSlots.reserveCapacity(region.slots.count)

        for slot in region.slots {
            guard let forecastIntensity = slot.intensity.forecast else {
                continue
            }

            let from = try CarbonAPIDateParser.date(from: slot.from)
            let to = try CarbonAPIDateParser.date(from: slot.to)

            guard to > from else {
                throw CarbonAPIError.unusableForecast
            }

            mappedSlots.append(
                CarbonForecastSlot(
                    from: from,
                    to: to,
                    forecastIntensity: forecastIntensity,
                    regionName: resolvedRegionName,
                    regionID: region.regionID,
                    indexLabel: normalizedIndex(slot.intensity.index)
                )
            )
        }

        guard mappedSlots.isEmpty == false else {
            throw CarbonAPIError.unusableForecast
        }

        return mappedSlots
    }

    private func resolvedRegionName(for region: CarbonRegionalDataDTO) throws -> String {
        let candidates = [region.shortName, region.dnoRegion]

        for candidate in candidates {
            let trimmed = candidate?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            if trimmed.isEmpty == false {
                return trimmed
            }
        }

        throw CarbonAPIError.unusableForecast
    }

    private func normalizedIndex(_ value: String?) -> String? {
        let trimmedValue = value?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return trimmedValue.isEmpty ? nil : trimmedValue
    }
}
