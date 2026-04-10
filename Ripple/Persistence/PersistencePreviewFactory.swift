import Foundation

/// Sample persistence objects used by previews and local development.
enum PersistencePreviewFactory {
    static func savedTask(
        kind: TaskKind = .laundry,
        isFavorite: Bool = true
    ) -> SavedTask {
        SavedTask(
            name: kind.defaultName,
            iconSystemName: kind.defaultIconSystemName,
            durationMinutes: kind.defaultDurationMinutes,
            earliestStartHour: 7,
            latestEndHour: 22,
            isFavorite: isFavorite,
            createdAt: sampleDate(hour: 7),
            updatedAt: sampleDate(hour: 8, minute: 15)
        )
    }

    static func userSettings(preferredHomeTaskID: UUID? = nil) -> UserSettings {
        UserSettings(
            outwardPostcode: "M1",
            displayRegionName: "North West England",
            reducedMotionOverride: nil,
            preferredHomeTaskID: preferredHomeTaskID
        )
    }

    static func forecastCache(postcode: String = "M1") -> ForecastCache {
        let cache = ForecastCache(
            postcode: postcode,
            fetchedAt: sampleDate(hour: 8, minute: 45),
            sourceMarker: "neso:v1"
        )

        try? cache.replaceSlots(with: cachedForecastSlots())
        return cache
    }

    static func cachedForecastSlots() -> [CachedForecastSlot] {
        DomainPreviewFactory
            .carbonForecastSlots()
            .map { slot in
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

    private static func sampleDate(hour: Int, minute: Int = 0) -> Date {
        let components = DateComponents(
            calendar: Calendar(identifier: .gregorian),
            timeZone: TimeZone(secondsFromGMT: 0),
            year: 2026,
            month: 4,
            day: 10,
            hour: hour,
            minute: minute
        )

        return components.date ?? .distantFuture
    }
}
