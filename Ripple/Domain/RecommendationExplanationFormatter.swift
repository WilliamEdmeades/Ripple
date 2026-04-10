import Foundation

/// Builds plain-English recommendation text from calculated windows.
struct RecommendationExplanationFormatter {
    private let calendar: Calendar

    init(calendar: Calendar = .current) {
        self.calendar = calendar
    }

    func explanation(
        for task: FlexibleTask,
        bestWindow: RecommendationWindow?,
        fallbackWindows: [RecommendationWindow],
        generatedAt: Date
    ) -> String {
        guard let bestWindow else {
            return "No upcoming \(task.name.lowercased()) window fits within the allowed hours and available forecast data."
        }

        let durationLabel = durationDescription(minutes: task.durationMinutes)
        let bestWindowLabel = windowLabel(for: bestWindow, relativeTo: generatedAt)
        let fallbackNote: String

        switch fallbackWindows.count {
        case 0:
            fallbackNote = "No backup windows are available in the current forecast."
        case 1:
            fallbackNote = "One backup window is available if you miss it."
        default:
            fallbackNote = "Two backup windows are available if you need alternatives."
        }

        return "The cleanest upcoming \(durationLabel) for \(task.name) is \(bestWindowLabel) in \(bestWindow.regionName). \(fallbackNote)"
    }

    func comparisonNote(bestWindow: RecommendationWindow?, fallbackWindows: [RecommendationWindow]) -> String? {
        guard let bestWindow, let firstFallback = fallbackWindows.first else {
            return nil
        }

        let difference = firstFallback.averageForecastIntensity - bestWindow.averageForecastIntensity

        if abs(difference) < 0.1 {
            return "The top options are effectively tied, so Ripple lists the earliest start first."
        }

        let roundedBest = roundedIntensity(bestWindow.averageForecastIntensity)
        let roundedDifference = roundedIntensity(abs(difference))
        return "The winning window averages about \(roundedBest) gCO2/kWh, around \(roundedDifference) lower than the next best option."
    }

    private func windowLabel(for window: RecommendationWindow, relativeTo referenceDate: Date) -> String {
        let startDayLabel: String

        if calendar.isDate(window.startDate, inSameDayAs: referenceDate) {
            startDayLabel = "today"
        } else if
            let tomorrow = calendar.date(byAdding: .day, value: 1, to: referenceDate),
            calendar.isDate(window.startDate, inSameDayAs: tomorrow)
        {
            startDayLabel = "tomorrow"
        } else {
            startDayLabel = weekdayFormatter.string(from: window.startDate)
        }

        return "\(startDayLabel) from \(timeFormatter.string(from: window.startDate)) to \(timeFormatter.string(from: window.endDate))"
    }

    private func durationDescription(minutes: Int) -> String {
        if minutes % 60 == 0 {
            let hours = minutes / 60
            return hours == 1 ? "1-hour window" : "\(hours)-hour window"
        }

        return "\(minutes)-minute window"
    }

    private func roundedIntensity(_ value: Double) -> Int {
        Int(value.rounded())
    }

    private var timeFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeStyle = .short
        formatter.dateStyle = .none
        return formatter
    }

    private var weekdayFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.setLocalizedDateFormatFromTemplate("EEE")
        return formatter
    }
}
