import Foundation

/// Errors surfaced by the NESO API layer.
nonisolated enum CarbonAPIError: LocalizedError, Sendable {
    case invalidPostcode(String)
    case malformedURL
    case requestFailed(statusCode: Int)
    case networkFailure(underlying: Error)
    case decodingFailure(underlying: Error)
    case emptyForecast
    case unusableForecast

    var errorDescription: String? {
        switch self {
        case let .invalidPostcode(value):
            "The postcode '\(value)' is not a valid outward postcode."
        case .malformedURL:
            "The carbon intensity request URL could not be created."
        case let .requestFailed(statusCode):
            "The carbon intensity service returned status code \(statusCode)."
        case let .networkFailure(underlying):
            "The carbon intensity request failed: \(underlying.localizedDescription)"
        case let .decodingFailure(underlying):
            "The carbon intensity response could not be decoded: \(underlying.localizedDescription)"
        case .emptyForecast:
            "The carbon intensity service returned no usable forecast slots."
        case .unusableForecast:
            "The carbon intensity response did not contain usable forecast data."
        }
    }
}
