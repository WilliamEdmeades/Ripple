import Foundation

/// A candidate time window that can be recommended for a saved task.
struct RecommendationWindow: Codable, Hashable, Sendable {
    let startDate: Date
    let endDate: Date
    let regionName: String
    let averageForecastIntensity: Double
    let lowestForecastIntensity: Int
    let slotCount: Int
}
