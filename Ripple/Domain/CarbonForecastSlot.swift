import Foundation

/// A normalized forecast interval used by recommendation logic and UI state.
nonisolated struct CarbonForecastSlot: Codable, Hashable, Identifiable, Sendable {
    /// A stable identifier built from the slot start time and region.
    var id: String {
        "\(regionID ?? -1)-\(from.timeIntervalSinceReferenceDate)"
    }

    let from: Date
    let to: Date
    let forecastIntensity: Int
    let regionName: String
    let regionID: Int?
    let indexLabel: String?
}
