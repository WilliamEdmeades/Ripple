import Foundation

/// Parses API date strings and formats request path dates for the NESO endpoints used by Ripple.
enum CarbonAPIDateParser {
    private static let requestFormatter = makeFormatter(format: "yyyy-MM-dd'T'HH:mm'Z'")
    private static let responseFormatters = [
        makeFormatter(format: "yyyy-MM-dd'T'HH:mm'Z'"),
        makeFormatter(format: "yyyy-MM-dd'T'HH:mm:ss'Z'"),
        makeFormatter(format: "yyyy-MM-dd'T'HH:mmXXXXX"),
        makeFormatter(format: "yyyy-MM-dd'T'HH:mm:ssXXXXX")
    ]

    static func requestPathComponent(from date: Date) -> String {
        requestFormatter.string(from: date)
    }

    static func date(from value: String) throws -> Date {
        for formatter in responseFormatters {
            if let parsedDate = formatter.date(from: value) {
                return parsedDate
            }
        }

        throw CarbonAPIError.unusableForecast
    }

    private static func makeFormatter(format: String) -> DateFormatter {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = format
        return formatter
    }
}
