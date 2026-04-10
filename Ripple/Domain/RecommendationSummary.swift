import Foundation

/// A lightweight summary shown on the home screen or in widgets.
struct RecommendationSummary: Codable, Hashable, Sendable {
    let taskID: UUID
    let taskName: String
    let bestWindow: RecommendationWindow?
    let fallbackWindows: [RecommendationWindow]
    let explanation: String
    let winningAverageIntensity: Double?
    let comparisonNote: String?
    let generatedAt: Date
}
