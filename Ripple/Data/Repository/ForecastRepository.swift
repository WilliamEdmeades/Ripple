import Foundation

/// Controls whether a forecast request may reuse fresh cache or must refresh remotely.
nonisolated enum ForecastRequestPolicy: Sendable, Equatable {
    case standard
    case forceRefresh
}

/// Loads normalized forecast data for Ripple while exposing freshness to the UI.
protocol ForecastRepository: Sendable {
    /// Returns forecast data from cache or the network for the supplied outward postcode.
    func forecast(
        for outwardPostcode: String,
        from startDate: Date,
        policy: ForecastRequestPolicy
    ) async -> ForecastRepositoryResult
}

extension ForecastRepository {
    func forecast(for outwardPostcode: String, from startDate: Date) async -> ForecastRepositoryResult {
        await forecast(for: outwardPostcode, from: startDate, policy: .standard)
    }
}
