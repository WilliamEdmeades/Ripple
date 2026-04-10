import Foundation

enum TestDateFactory {
    static func date(
        year: Int = 2026,
        month: Int = 4,
        day: Int = 10,
        hour: Int,
        minute: Int = 0
    ) -> Date {
        let components = DateComponents(
            calendar: Calendar(identifier: .gregorian),
            timeZone: TimeZone(secondsFromGMT: 0),
            year: year,
            month: month,
            day: day,
            hour: hour,
            minute: minute
        )

        return components.date ?? .distantFuture
    }
}
