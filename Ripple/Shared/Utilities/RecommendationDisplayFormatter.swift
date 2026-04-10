import Foundation

/// Formats recommendation data into calm, UI-ready strings.
struct RecommendationDisplayFormatter {
    private let calendar: Calendar

    init(calendar: Calendar = .current) {
        self.calendar = calendar
    }

    func windowLabel(for window: RecommendationWindow, relativeTo referenceDate: Date) -> String {
        "\(dayLabel(for: window.startDate, relativeTo: referenceDate)) from \(timeLabel(for: window.startDate)) to \(timeLabel(for: window.endDate))"
    }

    func durationAndHoursLabel(for task: FlexibleTask) -> String {
        if task.earliestStartHour <= task.latestEndHour {
            return "\(durationLabel(minutes: task.durationMinutes)) between \(hourLabel(for: task.earliestStartHour)) and \(hourLabel(for: task.latestEndHour))"
        }

        return "\(durationLabel(minutes: task.durationMinutes)) from \(hourLabel(for: task.earliestStartHour)) into \(hourLabel(for: task.latestEndHour))"
    }

    func intensityLabel(_ value: Double?) -> String {
        guard let value else {
            return "Forecast intensity unavailable"
        }

        return "Average \(Int(value.rounded())) gCO2/kWh"
    }

    func lastUpdatedLabel(for date: Date, relativeTo referenceDate: Date) -> String {
        let prefix: String
        if calendar.isDate(date, inSameDayAs: referenceDate) {
            prefix = "Updated today"
        } else if
            let yesterday = calendar.date(byAdding: .day, value: -1, to: referenceDate),
            calendar.isDate(date, inSameDayAs: yesterday)
        {
            prefix = "Updated yesterday"
        } else {
            prefix = "Updated \(date.formatted(.dateTime.month(.abbreviated).day()))"
        }

        return "\(prefix) at \(timeLabel(for: date))"
    }

    func staleBannerLabel(lastUpdated date: Date, relativeTo referenceDate: Date) -> String {
        "Showing the last saved forecast for now. \(lastUpdatedLabel(for: date, relativeTo: referenceDate))."
    }

    func unavailableWindowLabel() -> String {
        "No suitable window in the current forecast"
    }

    func recommendationAccessibilityLabel(
        title: String,
        window: RecommendationWindow?,
        intensity: Double?,
        regionName: String
    ) -> String {
        guard let window else {
            return "\(title). No suitable recommendation is available in \(regionName)."
        }

        return "\(title). \(windowLabel(for: window, relativeTo: window.startDate)). \(intensityLabel(intensity)). \(regionName)."
    }

    private func dayLabel(for date: Date, relativeTo referenceDate: Date) -> String {
        if calendar.isDate(date, inSameDayAs: referenceDate) {
            return "Today"
        }

        if
            let tomorrow = calendar.date(byAdding: .day, value: 1, to: referenceDate),
            calendar.isDate(date, inSameDayAs: tomorrow)
        {
            return "Tomorrow"
        }

        return date.formatted(.dateTime.weekday(.wide))
    }

    private func timeLabel(for date: Date) -> String {
        date.formatted(.dateTime.hour().minute())
    }

    private func hourLabel(for hour: Int) -> String {
        let startOfDay = calendar.startOfDay(for: .now)
        let date = calendar.date(byAdding: .hour, value: hour, to: startOfDay) ?? .now

        return timeLabel(for: date)
    }

    private func durationLabel(minutes: Int) -> String {
        if minutes % 60 == 0 {
            let hours = minutes / 60
            return hours == 1 ? "1 hour" : "\(hours) hours"
        }

        return "\(minutes) minutes"
    }
}
