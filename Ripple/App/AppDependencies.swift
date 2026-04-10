import Foundation
import SwiftData

/// Holds the shared services used by the main Ripple app flow.
@MainActor
final class AppDependencies {
    let modelContainer: ModelContainer
    let apiClient: any CarbonAPIClient
    let forecastRepository: any ForecastRepository
    let recommendationEngine: RecommendationEngine

    init(
        modelContainer: ModelContainer,
        apiClient: any CarbonAPIClient,
        forecastRepository: any ForecastRepository,
        recommendationEngine: RecommendationEngine? = nil
    ) {
        self.modelContainer = modelContainer
        self.apiClient = apiClient
        self.forecastRepository = forecastRepository
        self.recommendationEngine = recommendationEngine ?? RecommendationEngine()
    }

    static func live() -> AppDependencies {
        let container = makeModelContainer()
        let apiClient = LiveCarbonAPIClient()
        let repository = LiveForecastRepository(
            apiClient: apiClient,
            modelContainer: container,
            cachePolicy: .standard,
            cacheMapper: ForecastCacheMapper()
        )

        return AppDependencies(
            modelContainer: container,
            apiClient: apiClient,
            forecastRepository: repository
        )
    }

    private static func makeModelContainer() -> ModelContainer {
        let schema = Schema([
            SavedTask.self,
            UserSettings.self,
            ForecastCache.self
        ])
        let configuration = ModelConfiguration(schema: schema)

        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Failed to create Ripple model container: \(error.localizedDescription)")
        }
    }
}
