import Foundation

/// Defines the forecast and region lookup operations supported by Ripple's NESO API layer.
protocol CarbonAPIClient: Sendable {
    /// Fetches a 48-hour regional forecast for the supplied outward postcode.
    func forecast(for outwardPostcode: String, from startDate: Date) async throws -> [CarbonForecastSlot]

    /// Fetches the current regional slot for the supplied outward postcode.
    func currentRegionalSlot(for outwardPostcode: String) async throws -> CarbonForecastSlot
}
