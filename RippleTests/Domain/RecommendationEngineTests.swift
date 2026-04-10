import Foundation
import Testing
@testable import Ripple

@Suite("Recommendation Engine")
struct RecommendationEngineTests {
    private let engine = RecommendationEngine(
        calendar: Calendar(identifier: .gregorian)
    )

    @Test("chooses the lowest average candidate and keeps two fallbacks")
    func choosesBestWindowAndFallbacks() throws {
        let summary = engine.summary(
            for: FlexibleTask(
                id: UUID(),
                name: "Laundry",
                iconSystemName: "washer",
                durationMinutes: 60,
                earliestStartHour: 7,
                latestEndHour: 22
            ),
            using: [
                slot(hour: 9, minute: 0, intensity: 140),
                slot(hour: 9, minute: 30, intensity: 100),
                slot(hour: 10, minute: 0, intensity: 80),
                slot(hour: 10, minute: 30, intensity: 160),
                slot(hour: 11, minute: 0, intensity: 90),
                slot(hour: 11, minute: 30, intensity: 95),
            ],
            now: TestDateFactory.date(hour: 8, minute: 45)
        )

        let bestWindow = try #require(summary.bestWindow)

        #expect(bestWindow.startDate == TestDateFactory.date(hour: 9, minute: 30))
        #expect(bestWindow.endDate == TestDateFactory.date(hour: 10, minute: 30))
        #expect(summary.winningAverageIntensity == 90.0)
        #expect(summary.fallbackWindows.count == 2)
        #expect(summary.fallbackWindows.first?.startDate == TestDateFactory.date(hour: 11))
    }

    @Test("breaks ties by using the earliest start")
    func breaksTiesByEarliestStart() {
        let summary = engine.summary(
            for: FlexibleTask(
                id: UUID(),
                name: "Charge Devices",
                iconSystemName: "powerplug",
                durationMinutes: 60,
                earliestStartHour: 7,
                latestEndHour: 22
            ),
            using: [
                slot(hour: 9, minute: 0, intensity: 100),
                slot(hour: 9, minute: 30, intensity: 100),
                slot(hour: 10, minute: 0, intensity: 100),
                slot(hour: 10, minute: 30, intensity: 100),
            ],
            now: TestDateFactory.date(hour: 8, minute: 45)
        )

        #expect(summary.bestWindow?.startDate == TestDateFactory.date(hour: 9))
        #expect(summary.fallbackWindows.first?.startDate == TestDateFactory.date(hour: 9, minute: 30))
        #expect(summary.comparisonNote == "The top options are effectively tied, so Ripple lists the earliest start first.")
    }

    @Test("returns no recommendation when no slot fits the task rules")
    func returnsNoRecommendationWhenNoWindowIsValid() {
        let summary = engine.summary(
            for: FlexibleTask(
                id: UUID(),
                name: "Dishwasher",
                iconSystemName: "fork.knife",
                durationMinutes: 90,
                earliestStartHour: 20,
                latestEndHour: 21
            ),
            using: [
                slot(hour: 9, minute: 0, intensity: 112),
                slot(hour: 9, minute: 30, intensity: 104),
                slot(hour: 10, minute: 0, intensity: 96),
            ],
            now: TestDateFactory.date(hour: 8, minute: 45)
        )

        #expect(summary.bestWindow == nil)
        #expect(summary.fallbackWindows.isEmpty)
        #expect(summary.winningAverageIntensity == nil)
    }

    @Test("supports windows that cross midnight when the task allows it")
    func supportsCrossingMidnightWindows() {
        let summary = engine.summary(
            for: FlexibleTask(
                id: UUID(),
                name: "General Task",
                iconSystemName: "checklist",
                durationMinutes: 60,
                earliestStartHour: 22,
                latestEndHour: 2
            ),
            using: [
                slot(day: 10, hour: 23, minute: 0, intensity: 120),
                slot(day: 10, hour: 23, minute: 30, intensity: 80),
                slot(day: 11, hour: 0, minute: 0, intensity: 70),
                slot(day: 11, hour: 0, minute: 30, intensity: 140),
            ],
            now: TestDateFactory.date(hour: 22)
        )

        #expect(summary.bestWindow?.startDate == TestDateFactory.date(hour: 23, minute: 30))
        #expect(summary.bestWindow?.endDate == TestDateFactory.date(day: 11, hour: 0, minute: 30))
    }

    private func slot(
        day: Int = 10,
        hour: Int,
        minute: Int,
        intensity: Int
    ) -> CarbonForecastSlot {
        let from = TestDateFactory.date(day: day, hour: hour, minute: minute)
        let to = Calendar(identifier: .gregorian).date(
            byAdding: .minute,
            value: 30,
            to: from
        ) ?? from

        return CarbonForecastSlot(
            from: from,
            to: to,
            forecastIntensity: intensity,
            regionName: "North West England",
            regionID: 3,
            indexLabel: intensity < 100 ? "low" : "moderate"
        )
    }
}
