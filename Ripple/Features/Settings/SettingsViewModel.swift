import Foundation
import Observation
import SwiftData

/// Loads and updates Ripple's small settings screen.
@MainActor
@Observable
final class SettingsViewModel {
    enum State {
        case loading
        case ready
        case failure(title: String, message: String)
    }

    var state: State = .loading
    var postcode = ""
    var regionName = ""
    var infoMessage: String?
    var errorMessage: String?
    var isSavingPostcode = false
    var isRefreshing = false

    private let modelContainer: ModelContainer
    private let apiClient: any CarbonAPIClient
    private let repository: any ForecastRepository
    private let now: @Sendable () -> Date
    private var hasLoaded = false
    private var persistedPostcode = ""

    init(
        modelContainer: ModelContainer,
        apiClient: any CarbonAPIClient,
        repository: any ForecastRepository,
        now: @escaping @Sendable () -> Date = { .now }
    ) {
        self.modelContainer = modelContainer
        self.apiClient = apiClient
        self.repository = repository
        self.now = now
    }

    var canSavePostcode: Bool {
        postcode.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false && isSavingPostcode == false
    }

    var canRefresh: Bool {
        isRefreshing == false && isSavingPostcode == false && persistedPostcode.isEmpty == false
    }

    func loadIfNeeded() {
        guard hasLoaded == false else {
            return
        }

        hasLoaded = true
        load()
    }

    func refreshIfLoaded() {
        guard hasLoaded else {
            return
        }

        load()
    }

    func savePostcode() async {
        infoMessage = nil
        errorMessage = nil

        do {
            let normalizedPostcode = try OutwardPostcodeNormalizer.normalize(postcode)
            isSavingPostcode = true
            defer { isSavingPostcode = false }

            let regionSlot = try await apiClient.currentRegionalSlot(for: normalizedPostcode)
            let context = ModelContext(modelContainer)
            let settings = try context.fetchUserSettings() ?? UserSettings(
                outwardPostcode: normalizedPostcode,
                displayRegionName: regionSlot.regionName
            )

            if settings.modelContext == nil {
                context.insert(settings)
            }

            settings.outwardPostcode = normalizedPostcode
            settings.displayRegionName = regionSlot.regionName
            try context.save()

            postcode = normalizedPostcode
            persistedPostcode = normalizedPostcode
            regionName = regionSlot.regionName
            state = .ready
            infoMessage = "Using \(normalizedPostcode) for \(regionSlot.regionName)."
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func refreshForecast() async {
        guard persistedPostcode.isEmpty == false else {
            errorMessage = "Save your postcode before refreshing the forecast."
            return
        }

        infoMessage = nil
        errorMessage = nil
        isRefreshing = true
        defer { isRefreshing = false }

        let result = await repository.forecast(
            for: persistedPostcode,
            from: now(),
            policy: .forceRefresh
        )

        switch result {
        case let .fresh(snapshot):
            infoMessage = "Forecast refreshed at \(snapshot.fetchedAt.formatted(.dateTime.hour().minute()))."
        case let .cached(snapshot):
            infoMessage = "The latest saved forecast is still current. Updated at \(snapshot.fetchedAt.formatted(.dateTime.hour().minute()))."
        case let .staleFallback(snapshot, _):
            infoMessage = "Live refresh failed, so Ripple kept the saved forecast from \(snapshot.fetchedAt.formatted(.dateTime.hour().minute()))."
        case let .failure(error):
            errorMessage = error.errorDescription ?? "Ripple could not refresh the forecast right now."
        }
    }

    private func load() {
        do {
            let context = ModelContext(modelContainer)

            guard let settings = try context.fetchUserSettings() else {
                state = .failure(
                    title: "Setup required",
                    message: "Ripple needs an outward postcode before settings can load."
                )
                return
            }

            postcode = settings.outwardPostcode
            persistedPostcode = settings.outwardPostcode
            regionName = settings.displayRegionName
            state = .ready
        } catch {
            state = .failure(
                title: "Settings unavailable",
                message: error.localizedDescription
            )
        }
    }
}
