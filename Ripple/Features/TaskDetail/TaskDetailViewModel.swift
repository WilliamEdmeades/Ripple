import Foundation
import Observation
import SwiftData

/// Loads the selected task and its recommendation details for the detail screen.
@MainActor
@Observable
final class TaskDetailViewModel {
    enum State {
        case loading
        case content(TaskDetailContent)
        case stale(TaskDetailContent, message: String)
        case failure(TaskDetailFailureState)
    }

    struct TaskDetailContent {
        let taskName: String
        let iconSystemName: String
        let scheduleLabel: String
        let regionName: String
        let lastUpdatedLabel: String
        let highlightDate: Date
        let bestCard: RecommendationCardModel?
        let fallbackCards: [RecommendationCardModel]
        let explanation: String
        let comparisonNote: String?
    }

    struct TaskDetailFailureState {
        let title: String
        let message: String
    }

    var state: State = .loading

    private let taskID: UUID
    private let modelContainer: ModelContainer
    private let repository: any ForecastRepository
    private let recommendationEngine: RecommendationEngine
    private let displayFormatter: RecommendationDisplayFormatter
    private let now: @Sendable () -> Date
    private var hasLoaded = false
    private var isLoading = false

    init(
        taskID: UUID,
        modelContainer: ModelContainer,
        repository: any ForecastRepository,
        recommendationEngine: RecommendationEngine,
        displayFormatter: RecommendationDisplayFormatter? = nil,
        now: @escaping @Sendable () -> Date = { .now }
    ) {
        self.taskID = taskID
        self.modelContainer = modelContainer
        self.repository = repository
        self.recommendationEngine = recommendationEngine
        self.displayFormatter = displayFormatter ?? RecommendationDisplayFormatter()
        self.now = now
    }

    func loadIfNeeded() async {
        guard hasLoaded == false else {
            return
        }

        hasLoaded = true
        await load(showLoadingState: true, policy: .standard)
    }

    func refresh(forceRemote: Bool = false) async {
        await load(
            showLoadingState: false,
            policy: forceRemote ? .forceRefresh : .standard
        )
    }

    func refreshIfLoaded() async {
        guard hasLoaded else {
            return
        }

        await refresh()
    }

    private func load(
        showLoadingState: Bool,
        policy: ForecastRequestPolicy
    ) async {
        guard isLoading == false else {
            return
        }

        isLoading = true
        defer { isLoading = false }

        if showLoadingState {
            state = .loading
        }

        do {
            let context = ModelContext(modelContainer)

            guard let settings = try context.fetchUserSettings() else {
                state = .failure(
                    TaskDetailFailureState(
                        title: "Setup required",
                        message: "Ripple needs your outward postcode before it can load this task."
                    )
                )
                return
            }

            guard let task = try context.fetchSavedTask(id: taskID) else {
                state = .failure(
                    TaskDetailFailureState(
                        title: "Task unavailable",
                        message: "Ripple could not find that task."
                    )
                )
                return
            }

            let result = await repository.forecast(
                for: settings.outwardPostcode,
                from: now(),
                policy: policy
            )
            let currentDate = now()

            switch result.loadState {
            case .loading:
                state = .loading
            case let .success(snapshot, _):
                state = .content(
                    makeContent(
                        task: task,
                        snapshot: snapshot,
                        regionName: settings.displayRegionName,
                        now: currentDate
                    )
                )
            case let .staleSuccess(snapshot, _):
                state = .stale(
                    makeContent(
                        task: task,
                        snapshot: snapshot,
                        regionName: settings.displayRegionName,
                        now: currentDate
                    ),
                    message: displayFormatter.staleBannerLabel(
                        lastUpdated: snapshot.fetchedAt,
                        relativeTo: currentDate
                    )
                )
            case .empty:
                state = .failure(
                    TaskDetailFailureState(
                        title: "No forecast available",
                        message: "Ripple could not find a usable forecast for this task right now."
                    )
                )
            case let .failure(error):
                state = .failure(
                    TaskDetailFailureState(
                        title: "Forecast unavailable",
                        message: error.errorDescription ?? "Ripple could not load this task right now."
                    )
                )
            }
        } catch {
            state = .failure(
                TaskDetailFailureState(
                    title: "Ripple hit a problem",
                    message: error.localizedDescription
                )
            )
        }
    }

    private func makeContent(
        task: SavedTask,
        snapshot: ForecastSnapshot,
        regionName: String,
        now: Date
    ) -> TaskDetailContent {
        let summary = recommendationEngine.summary(
            for: task.flexibleTask,
            using: snapshot.slots,
            now: now
        )
        let resolvedRegionName = summary.bestWindow?.regionName ?? snapshot.slots.first?.regionName ?? regionName

        return TaskDetailContent(
            taskName: task.name,
            iconSystemName: task.iconSystemName,
            scheduleLabel: displayFormatter.durationAndHoursLabel(for: task.flexibleTask),
            regionName: resolvedRegionName,
            lastUpdatedLabel: displayFormatter.lastUpdatedLabel(
                for: snapshot.fetchedAt,
                relativeTo: now
            ),
            highlightDate: snapshot.fetchedAt,
            bestCard: makeCard(
                title: "Best window",
                symbolName: "sparkles",
                window: summary.bestWindow,
                intensity: summary.winningAverageIntensity,
                generatedAt: summary.generatedAt,
                regionName: resolvedRegionName,
                emphasized: true
            ),
            fallbackCards: summary.fallbackWindows.enumerated().compactMap { index, window in
                makeCard(
                    title: "Alternative \(index + 1)",
                    symbolName: "clock.arrow.circlepath",
                    window: window,
                    intensity: window.averageForecastIntensity,
                    generatedAt: summary.generatedAt,
                    regionName: window.regionName,
                    emphasized: false
                )
            },
            explanation: summary.explanation,
            comparisonNote: summary.comparisonNote
        )
    }

    private func makeCard(
        title: String,
        symbolName: String,
        window: RecommendationWindow?,
        intensity: Double?,
        generatedAt: Date,
        regionName: String,
        emphasized: Bool
    ) -> RecommendationCardModel? {
        guard let window else {
            return nil
        }

        return RecommendationCardModel(
            id: "\(title)-\(window.startDate.timeIntervalSinceReferenceDate)",
            overline: title,
            title: displayFormatter.windowLabel(for: window, relativeTo: generatedAt),
            subtitle: displayFormatter.intensityLabel(intensity),
            detail: regionName,
            footnote: nil,
            symbolName: symbolName,
            accessibilityLabel: displayFormatter.recommendationAccessibilityLabel(
                title: title,
                window: window,
                intensity: intensity,
                regionName: regionName
            ),
            isEmphasized: emphasized
        )
    }
}
