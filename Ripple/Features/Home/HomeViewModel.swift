import Foundation
import Observation
import SwiftData

/// Loads the home screen state from settings, saved tasks, and forecast data.
@MainActor
@Observable
final class HomeViewModel {
    enum State {
        case loading
        case content(HomeContent)
        case stale(HomeContent, message: String)
        case empty(HomeEmptyState)
        case failure(HomeFailureState)
    }

    struct HomeContent {
        let heroTaskID: UUID
        let heroCard: RecommendationCardModel
        let heroExplanation: String
        let regionName: String
        let lastUpdatedLabel: String
        let highlightDate: Date
        let rows: [TaskRow]
    }

    struct TaskRow: Identifiable {
        let id: UUID
        let title: String
        let subtitle: String
        let detail: String
        let symbolName: String
        let isFavorite: Bool
        let accessibilityLabel: String
    }

    struct HomeEmptyState {
        let title: String
        let message: String
    }

    struct HomeFailureState {
        let title: String
        let message: String
    }

    var state: State = .loading

    private let modelContainer: ModelContainer
    private let repository: any ForecastRepository
    private let recommendationEngine: RecommendationEngine
    private let displayFormatter: RecommendationDisplayFormatter
    private let now: @Sendable () -> Date
    private var hasLoaded = false
    private var isLoading = false

    init(
        modelContainer: ModelContainer,
        repository: any ForecastRepository,
        recommendationEngine: RecommendationEngine,
        displayFormatter: RecommendationDisplayFormatter? = nil,
        now: @escaping @Sendable () -> Date = { .now }
    ) {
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
                    HomeFailureState(
                        title: "Set up Ripple",
                        message: "Add your outward postcode first so Ripple can load the right regional forecast."
                    )
                )
                return
            }

            let tasks = try context.fetchSavedTasks()
            guard tasks.isEmpty == false else {
                state = .empty(
                    HomeEmptyState(
                        title: "No tasks yet",
                        message: "Ripple is ready. Add a flexible household task next to see a recommendation here."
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
                        settings: settings,
                        tasks: tasks,
                        snapshot: snapshot,
                        now: currentDate
                    )
                )
            case let .staleSuccess(snapshot, _):
                state = .stale(
                    makeContent(
                        settings: settings,
                        tasks: tasks,
                        snapshot: snapshot,
                        now: currentDate
                    ),
                    message: displayFormatter.staleBannerLabel(
                        lastUpdated: snapshot.fetchedAt,
                        relativeTo: currentDate
                    )
                )
            case .empty:
                state = .failure(
                    HomeFailureState(
                        title: "No forecast available",
                        message: "Ripple could not find a usable regional forecast right now."
                    )
                )
            case let .failure(error):
                state = .failure(
                    HomeFailureState(
                        title: "Forecast unavailable",
                        message: error.errorDescription ?? "Ripple could not load a forecast right now."
                    )
                )
            }
        } catch {
            state = .failure(
                HomeFailureState(
                    title: "Ripple hit a problem",
                    message: error.localizedDescription
                )
            )
        }
    }

    private func makeContent(
        settings: UserSettings,
        tasks: [SavedTask],
        snapshot: ForecastSnapshot,
        now: Date
    ) -> HomeContent {
        let favoriteTask = favoriteTask(from: tasks, preferredHomeTaskID: settings.preferredHomeTaskID)
        let favoriteSummary = recommendationEngine.summary(
            for: favoriteTask.flexibleTask,
            using: snapshot.slots,
            now: now
        )

        let heroCard = makeHeroCard(
            task: favoriteTask,
            summary: favoriteSummary,
            lastUpdatedLabel: displayFormatter.lastUpdatedLabel(
                for: snapshot.fetchedAt,
                relativeTo: now
            )
        )

        let rows = tasks
            .filter { $0.id != favoriteTask.id }
            .map { task in
                let summary = recommendationEngine.summary(
                    for: task.flexibleTask,
                    using: snapshot.slots,
                    now: now
                )
                return makeRow(task: task, summary: summary, regionName: settings.displayRegionName)
            }

        return HomeContent(
            heroTaskID: favoriteTask.id,
            heroCard: heroCard,
            heroExplanation: favoriteSummary.explanation,
            regionName: snapshot.slots.first?.regionName ?? settings.displayRegionName,
            lastUpdatedLabel: displayFormatter.lastUpdatedLabel(
                for: snapshot.fetchedAt,
                relativeTo: now
            ),
            highlightDate: snapshot.fetchedAt,
            rows: rows
        )
    }

    private func makeHeroCard(
        task: SavedTask,
        summary: RecommendationSummary,
        lastUpdatedLabel: String
    ) -> RecommendationCardModel {
        let windowTitle = summary.bestWindow.map {
            displayFormatter.windowLabel(for: $0, relativeTo: summary.generatedAt)
        } ?? displayFormatter.unavailableWindowLabel()

        let detail = summary.bestWindow.map {
            "\(displayFormatter.intensityLabel(summary.winningAverageIntensity)) in \($0.regionName)"
        } ?? displayFormatter.durationAndHoursLabel(for: task.flexibleTask)

        return RecommendationCardModel(
            id: task.id.uuidString,
            overline: "Best next window",
            title: task.name,
            subtitle: windowTitle,
            detail: detail,
            footnote: lastUpdatedLabel,
            symbolName: task.iconSystemName,
            accessibilityLabel: displayFormatter.recommendationAccessibilityLabel(
                title: task.name,
                window: summary.bestWindow,
                intensity: summary.winningAverageIntensity,
                regionName: summary.bestWindow?.regionName ?? "your region"
            ),
            isEmphasized: true
        )
    }

    private func makeRow(
        task: SavedTask,
        summary: RecommendationSummary,
        regionName: String
    ) -> TaskRow {
        let subtitle = summary.bestWindow.map {
            displayFormatter.windowLabel(for: $0, relativeTo: summary.generatedAt)
        } ?? displayFormatter.unavailableWindowLabel()
        let detail = summary.bestWindow.map { _ in
            displayFormatter.intensityLabel(summary.winningAverageIntensity)
        } ?? displayFormatter.durationAndHoursLabel(for: task.flexibleTask)

        return TaskRow(
            id: task.id,
            title: task.name,
            subtitle: subtitle,
            detail: detail,
            symbolName: task.iconSystemName,
            isFavorite: task.isFavorite,
            accessibilityLabel: displayFormatter.recommendationAccessibilityLabel(
                title: task.name,
                window: summary.bestWindow,
                intensity: summary.winningAverageIntensity,
                regionName: summary.bestWindow?.regionName ?? regionName
            )
        )
    }

    private func favoriteTask(
        from tasks: [SavedTask],
        preferredHomeTaskID: UUID?
    ) -> SavedTask {
        if let preferredHomeTaskID, let preferredTask = tasks.first(where: { $0.id == preferredHomeTaskID }) {
            return preferredTask
        }

        if let favoriteTask = tasks.first(where: { $0.isFavorite }) {
            return favoriteTask
        }

        return tasks[0]
    }
}
