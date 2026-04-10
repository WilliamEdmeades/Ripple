import Foundation

/// A failure returned when no usable forecast data can be loaded.
nonisolated enum ForecastRepositoryFailure: LocalizedError, Sendable, Equatable {
    case invalidPostcode(String)
    case noUsableData(message: String)

    init(error: Error) {
        if let apiError = error as? CarbonAPIError {
            switch apiError {
            case let .invalidPostcode(value):
                self = .invalidPostcode(value)
            default:
                self = .noUsableData(message: apiError.localizedDescription)
            }
            return
        }

        self = .noUsableData(message: error.localizedDescription)
    }

    var errorDescription: String? {
        switch self {
        case let .invalidPostcode(value):
            "The postcode '\(value)' is not valid."
        case let .noUsableData(message):
            message
        }
    }
}
