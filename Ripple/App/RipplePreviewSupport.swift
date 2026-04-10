#if DEBUG
import Foundation
import SwiftData

private nonisolated enum RipplePreviewData {
    static let now = DateComponents(
        calendar: Calendar(identifier: .gregorian),
        timeZone: TimeZone(secondsFromGMT: 0),
        year: 2026,
        month: 4,
        day: 10,
        hour: 8,
        minute: 45
    ).date ?? .distantFuture

    static let snapshot = ForecastSnapshot(
        outwardPostcode: "M1",
        fetchedAt: now,
        sourceMarker: "preview",
        slots: [
            CarbonForecastSlot(
                from: sampleDate(hour: 9),
                to: sampleDate(hour: 9, minute: 30),
                forecastIntensity: 112,
                regionName: "North West England",
                regionID: 3,
                indexLabel: "moderate"
            ),
            CarbonForecastSlot(
                from: sampleDate(hour: 9, minute: 30),
                to: sampleDate(hour: 10),
                forecastIntensity: 104,
                regionName: "North West England",
                regionID: 3,
                indexLabel: "moderate"
            ),
            CarbonForecastSlot(
                from: sampleDate(hour: 10),
                to: sampleDate(hour: 10, minute: 30),
                forecastIntensity: 96,
                regionName: "North West England",
                regionID: 3,
                indexLabel: "low"
            )
        ]
    )

    private static func sampleDate(hour: Int, minute: Int = 0) -> Date {
        DateComponents(
            calendar: Calendar(identifier: .gregorian),
            timeZone: TimeZone(secondsFromGMT: 0),
            year: 2026,
            month: 4,
            day: 10,
            hour: hour,
            minute: minute
        ).date ?? .distantFuture
    }
}

@MainActor
enum RipplePreviewSupport {
    static func setupViewModel() -> SetupViewModel {
        SetupViewModel(
            modelContainer: makeModelContainer(),
            apiClient: PreviewCarbonAPIClient()
        )
    }

    static func homeViewModel() -> HomeViewModel {
        let store = seededStore()

        return HomeViewModel(
            modelContainer: store.modelContainer,
            repository: PreviewForecastRepository(),
            recommendationEngine: RecommendationEngine(),
            now: { RipplePreviewData.now }
        )
    }

    static func taskDetailViewModel() -> TaskDetailViewModel {
        let store = seededStore()

        return TaskDetailViewModel(
            taskID: store.favoriteTaskID,
            modelContainer: store.modelContainer,
            repository: PreviewForecastRepository(),
            recommendationEngine: RecommendationEngine(),
            now: { RipplePreviewData.now }
        )
    }

    static func settingsViewModel() -> SettingsViewModel {
        let store = seededStore()

        return SettingsViewModel(
            modelContainer: store.modelContainer,
            apiClient: PreviewCarbonAPIClient(),
            repository: PreviewForecastRepository(),
            now: { RipplePreviewData.now }
        )
    }

    static func taskEditorViewModel() -> TaskEditorViewModel {
        TaskEditorViewModel(
            destination: .create,
            modelContainer: seededStore().modelContainer
        )
    }

    private struct SeededStore {
        let modelContainer: ModelContainer
        let favoriteTaskID: UUID
    }

    private static func seededStore() -> SeededStore {
        let modelContainer = makeModelContainer()
        let context = ModelContext(modelContainer)

        let favoriteTask = PersistencePreviewFactory.savedTask(kind: .laundry, isFavorite: true)
        let secondaryTasks = [
            PersistencePreviewFactory.savedTask(kind: .chargeDevices, isFavorite: false),
            PersistencePreviewFactory.savedTask(kind: .dishwasher, isFavorite: false)
        ]
        let settings = PersistencePreviewFactory.userSettings(preferredHomeTaskID: favoriteTask.id)

        context.insert(settings)
        context.insert(favoriteTask)
        for task in secondaryTasks {
            context.insert(task)
        }

        try? context.save()
        return SeededStore(
            modelContainer: modelContainer,
            favoriteTaskID: favoriteTask.id
        )
    }

    private static func makeModelContainer() -> ModelContainer {
        let schema = Schema([
            SavedTask.self,
            UserSettings.self,
            ForecastCache.self
        ])
        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: true
        )

        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Failed to create preview model container: \(error.localizedDescription)")
        }
    }
}

private actor PreviewCarbonAPIClient: CarbonAPIClient {
    func forecast(for outwardPostcode: String, from startDate: Date) async throws -> [CarbonForecastSlot] {
        RipplePreviewData.snapshot.slots
    }

    func currentRegionalSlot(for outwardPostcode: String) async throws -> CarbonForecastSlot {
        RipplePreviewData.snapshot.slots[0]
    }
}

private actor PreviewForecastRepository: ForecastRepository {
    func forecast(
        for outwardPostcode: String,
        from startDate: Date,
        policy: ForecastRequestPolicy
    ) async -> ForecastRepositoryResult {
        .fresh(RipplePreviewData.snapshot)
    }
}
#endif
