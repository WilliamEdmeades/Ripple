import Foundation

/// Calculates the best and fallback forecast windows for a flexible task.
struct RecommendationEngine {
    private let calendar: Calendar
    private let formatter: RecommendationExplanationFormatter
    private let contiguousTolerance: TimeInterval = 1

    init(
        calendar: Calendar = .current,
        formatter: RecommendationExplanationFormatter? = nil
    ) {
        self.calendar = calendar
        self.formatter = formatter ?? RecommendationExplanationFormatter(calendar: calendar)
    }

    /// Builds a recommendation summary from normalized forecast slots and task constraints.
    func summary(
        for task: FlexibleTask,
        using slots: [CarbonForecastSlot],
        now: Date
    ) -> RecommendationSummary {
        let eligibleSlots = eligibleSlots(from: slots, task: task, now: now)
        let candidates = candidateWindows(from: eligibleSlots, task: task)
        let rankedCandidates = rankedCandidates(from: candidates)

        guard let bestWindow = rankedCandidates.first else {
            return RecommendationSummary(
                taskID: task.id,
                taskName: task.name,
                bestWindow: nil,
                fallbackWindows: [],
                explanation: formatter.explanation(
                    for: task,
                    bestWindow: nil,
                    fallbackWindows: [],
                    generatedAt: now
                ),
                winningAverageIntensity: nil,
                comparisonNote: nil,
                generatedAt: now
            )
        }

        let fallbackWindows = Array(rankedCandidates.dropFirst().prefix(2))
        return RecommendationSummary(
            taskID: task.id,
            taskName: task.name,
            bestWindow: bestWindow,
            fallbackWindows: fallbackWindows,
            explanation: formatter.explanation(
                for: task,
                bestWindow: bestWindow,
                fallbackWindows: fallbackWindows,
                generatedAt: now
            ),
            winningAverageIntensity: bestWindow.averageForecastIntensity,
            comparisonNote: formatter.comparisonNote(
                bestWindow: bestWindow,
                fallbackWindows: fallbackWindows
            ),
            generatedAt: now
        )
    }

    /// Builds contiguous candidate windows that satisfy the task duration.
    func candidateWindows(
        from slots: [CarbonForecastSlot],
        task: FlexibleTask
    ) -> [RecommendationWindow] {
        let requiredDuration = TimeInterval(task.durationMinutes * 60)
        guard requiredDuration > 0 else {
            return []
        }

        var windows: [RecommendationWindow] = []

        for startIndex in slots.indices {
            let startSlot = slots[startIndex]
            let candidateEnd = startSlot.from.addingTimeInterval(requiredDuration)
            var upperBoundIndex = startIndex

            while upperBoundIndex < slots.count {
                if upperBoundIndex > startIndex {
                    let previousSlot = slots[upperBoundIndex - 1]
                    let currentSlot = slots[upperBoundIndex]
                    guard areContiguous(previousSlot, currentSlot) else {
                        break
                    }
                }

                let currentSlot = slots[upperBoundIndex]
                if currentSlot.to.addingTimeInterval(contiguousTolerance) >= candidateEnd {
                    if let window = makeWindow(
                        from: slots[startIndex...upperBoundIndex],
                        endDate: candidateEnd
                    ) {
                        windows.append(window)
                    }
                    break
                }

                upperBoundIndex += 1
            }
        }

        return windows
    }

    private func eligibleSlots(
        from slots: [CarbonForecastSlot],
        task: FlexibleTask,
        now: Date
    ) -> [CarbonForecastSlot] {
        slots
            .sorted { lhs, rhs in
                if lhs.from == rhs.from {
                    return lhs.forecastIntensity < rhs.forecastIntensity
                }

                return lhs.from < rhs.from
            }
            .filter { $0.from >= now }
            .filter { isAllowed(slot: $0, task: task) }
    }

    private func rankedCandidates(from windows: [RecommendationWindow]) -> [RecommendationWindow] {
        var distinctWindows: [RecommendationWindow] = []
        var seenIdentifiers = Set<String>()

        for window in windows.sorted(by: rank(_:_:)) {
            if seenIdentifiers.insert(window.id).inserted {
                distinctWindows.append(window)
            }
        }

        return distinctWindows
    }

    private func rank(_ lhs: RecommendationWindow, _ rhs: RecommendationWindow) -> Bool {
        if lhs.averageForecastIntensity != rhs.averageForecastIntensity {
            return lhs.averageForecastIntensity < rhs.averageForecastIntensity
        }

        if lhs.startDate != rhs.startDate {
            return lhs.startDate < rhs.startDate
        }

        if lhs.lowestForecastIntensity != rhs.lowestForecastIntensity {
            return lhs.lowestForecastIntensity < rhs.lowestForecastIntensity
        }

        return lhs.endDate < rhs.endDate
    }

    private func makeWindow(
        from slots: ArraySlice<CarbonForecastSlot>,
        endDate: Date
    ) -> RecommendationWindow? {
        guard let firstSlot = slots.first else {
            return nil
        }

        let startDate = firstSlot.from
        let requiredDuration = endDate.timeIntervalSince(startDate)
        guard requiredDuration > 0 else {
            return nil
        }

        var weightedIntensityTotal = 0.0
        var slotCount = 0
        var lowestForecastIntensity = Int.max

        for slot in slots {
            let overlapStart = max(slot.from, startDate)
            let overlapEnd = min(slot.to, endDate)
            let overlapDuration = overlapEnd.timeIntervalSince(overlapStart)

            guard overlapDuration > 0 else {
                continue
            }

            weightedIntensityTotal += Double(slot.forecastIntensity) * overlapDuration
            lowestForecastIntensity = min(lowestForecastIntensity, slot.forecastIntensity)
            slotCount += 1
        }

        guard slotCount > 0 else {
            return nil
        }

        return RecommendationWindow(
            startDate: startDate,
            endDate: endDate,
            regionName: firstSlot.regionName,
            averageForecastIntensity: weightedIntensityTotal / requiredDuration,
            lowestForecastIntensity: lowestForecastIntensity,
            slotCount: slotCount
        )
    }

    private func areContiguous(_ lhs: CarbonForecastSlot, _ rhs: CarbonForecastSlot) -> Bool {
        abs(rhs.from.timeIntervalSince(lhs.to)) <= contiguousTolerance
    }

    private func isAllowed(slot: CarbonForecastSlot, task: FlexibleTask) -> Bool {
        isAllowed(startDate: slot.from, endDate: slot.to, task: task)
    }

    private func isAllowed(
        startDate: Date,
        endDate: Date,
        task: FlexibleTask
    ) -> Bool {
        let startOfDay = calendar.startOfDay(for: startDate)
        let sameDayAllowedStart = calendar.date(byAdding: .hour, value: task.earliestStartHour, to: startOfDay)
        let sameDayAllowedEnd = calendar.date(byAdding: .hour, value: task.latestEndHour, to: startOfDay)

        guard let sameDayAllowedStart, let sameDayAllowedEnd else {
            return false
        }

        if task.earliestStartHour <= task.latestEndHour {
            return startDate >= sameDayAllowedStart && endDate <= sameDayAllowedEnd
        }

        let nextDayStart = calendar.date(byAdding: .day, value: 1, to: startOfDay)
        let nextDayAllowedEnd = nextDayStart.flatMap {
            calendar.date(byAdding: .hour, value: task.latestEndHour, to: $0)
        }

        let eveningWindowAllowed = nextDayAllowedEnd.map {
            startDate >= sameDayAllowedStart && endDate <= $0
        } ?? false
        let morningWindowAllowed = startDate >= startOfDay && endDate <= sameDayAllowedEnd

        return eveningWindowAllowed || morningWindowAllowed
    }
}

private extension RecommendationWindow {
    var id: String {
        "\(startDate.timeIntervalSinceReferenceDate)-\(endDate.timeIntervalSinceReferenceDate)"
    }
}
