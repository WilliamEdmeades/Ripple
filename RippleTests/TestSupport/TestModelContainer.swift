import SwiftData
@testable import Ripple

enum TestModelContainer {
    @MainActor
    static func make() throws -> ModelContainer {
        let schema = Schema([
            SavedTask.self,
            UserSettings.self,
            ForecastCache.self
        ])
        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: true
        )

        return try ModelContainer(for: schema, configurations: [configuration])
    }
}
