import Foundation

/// Sample domain objects used by previews and early UI work.
enum DomainPreviewFactory {
    static func flexibleTask(kind: TaskKind = .laundry) -> FlexibleTask {
        FlexibleTask(
            id: UUID(uuidString: "D31BAA8A-F1B5-4653-B1A0-1E1B67929E2E") ?? UUID(),
            name: kind.defaultName,
            iconSystemName: kind.defaultIconSystemName,
            durationMinutes: kind.defaultDurationMinutes,
            earliestStartHour: 7,
            latestEndHour: 22
        )
    }

    static func carbonForecastSlots() -> [CarbonForecastSlot] {
        [
            CarbonForecastSlot(
                from: sampleDate(hour: 9),
                to: sampleDate(hour: 9, minute: 30),
                forecastIntensity: 112,
                regionName: "North West England",
                regionID: 3,
                indexLabel: "moderate"
            ),
            CarbonForecastSlot(
                from: sampleDate(hour: 9, minute: 30),
                to: sampleDate(hour: 10),
                forecastIntensity: 104,
                regionName: "North West England",
                regionID: 3,
                indexLabel: "moderate"
            ),
            CarbonForecastSlot(
                from: sampleDate(hour: 10),
                to: sampleDate(hour: 10, minute: 30),
                forecastIntensity: 96,
                regionName: "North West England",
                regionID: 3,
                indexLabel: "low"
            )
        ]
    }

    static func recommendationWindow() -> RecommendationWindow {
        RecommendationWindow(
            startDate: sampleDate(hour: 9, minute: 30),
            endDate: sampleDate(hour: 11),
            regionName: "North West England",
            averageForecastIntensity: 100.7,
            lowestForecastIntensity: 96,
            slotCount: 3
        )
    }

    static func recommendationSummary(taskName: String = TaskKind.laundry.defaultName) -> RecommendationSummary {
        RecommendationSummary(
            taskID: flexibleTask().id,
            taskName: taskName,
            bestWindow: recommendationWindow(),
            fallbackWindows: [
                RecommendationWindow(
                    startDate: sampleDate(hour: 11),
                    endDate: sampleDate(hour: 12, minute: 30),
                    regionName: "North West England",
                    averageForecastIntensity: 108.0,
                    lowestForecastIntensity: 101,
                    slotCount: 3
                ),
                RecommendationWindow(
                    startDate: sampleDate(hour: 13),
                    endDate: sampleDate(hour: 14, minute: 30),
                    regionName: "North West England",
                    averageForecastIntensity: 114.0,
                    lowestForecastIntensity: 109,
                    slotCount: 3
                )
            ],
            explanation: "The cleanest upcoming 90-minute window for Laundry is today from 9:30 AM to 11:00 AM in North West England. Two backup windows are available if you need alternatives.",
            winningAverageIntensity: 100.7,
            comparisonNote: "The winning window averages about 101 gCO2/kWh, around 7 lower than the next best option.",
            generatedAt: sampleDate(hour: 8, minute: 45)
        )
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
