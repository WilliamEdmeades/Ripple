import Foundation
import Observation
import SwiftData

/// Handles postcode validation and setup persistence for the first launch flow.
@MainActor
@Observable
final class SetupViewModel {
    var postcode = ""
    var errorMessage: String?
    var isSaving = false

    private let modelContainer: ModelContainer
    private let apiClient: any CarbonAPIClient

    init(
        modelContainer: ModelContainer,
        apiClient: any CarbonAPIClient
    ) {
        self.modelContainer = modelContainer
        self.apiClient = apiClient
    }

    var helperText: String {
        "Ripple uses your outward postcode to match your NESO forecast region."
    }

    var canSubmit: Bool {
        postcode.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false && isSaving == false
    }

    func submit() async {
        let rawValue = postcode
        errorMessage = nil

        do {
            let normalizedPostcode = try OutwardPostcodeNormalizer.normalize(rawValue)
            isSaving = true
            defer { isSaving = false }

            let regionSlot = try await apiClient.currentRegionalSlot(for: normalizedPostcode)
            try saveSettings(
                outwardPostcode: normalizedPostcode,
                displayRegionName: regionSlot.regionName
            )
            postcode = normalizedPostcode
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func saveSettings(
        outwardPostcode: String,
        displayRegionName: String
    ) throws {
        let context = ModelContext(modelContainer)
        let settings = try context.fetchUserSettings() ?? UserSettings(
            outwardPostcode: outwardPostcode,
            displayRegionName: displayRegionName
        )

        if settings.modelContext == nil {
            context.insert(settings)
        }

        settings.outwardPostcode = outwardPostcode
        settings.displayRegionName = displayRegionName

        let seededTaskIDs = try seedStarterTasksIfNeeded(in: context)
        if settings.preferredHomeTaskID == nil {
            settings.preferredHomeTaskID = seededTaskIDs.first
        }

        try context.save()
    }

    private func seedStarterTasksIfNeeded(in context: ModelContext) throws -> [UUID] {
        guard try context.fetchSavedTasks().isEmpty else {
            return []
        }

        let starterTasks = [
            SavedTask(
                name: TaskKind.chargeDevices.defaultName,
                iconSystemName: TaskKind.chargeDevices.defaultIconSystemName,
                durationMinutes: TaskKind.chargeDevices.defaultDurationMinutes,
                earliestStartHour: TaskKind.chargeDevices.defaultEarliestStartHour,
                latestEndHour: TaskKind.chargeDevices.defaultLatestEndHour
            ),
            SavedTask(
                name: TaskKind.laundry.defaultName,
                iconSystemName: TaskKind.laundry.defaultIconSystemName,
                durationMinutes: TaskKind.laundry.defaultDurationMinutes,
                earliestStartHour: TaskKind.laundry.defaultEarliestStartHour,
                latestEndHour: TaskKind.laundry.defaultLatestEndHour,
                isFavorite: true
            ),
            SavedTask(
                name: TaskKind.dishwasher.defaultName,
                iconSystemName: TaskKind.dishwasher.defaultIconSystemName,
                durationMinutes: TaskKind.dishwasher.defaultDurationMinutes,
                earliestStartHour: TaskKind.dishwasher.defaultEarliestStartHour,
                latestEndHour: TaskKind.dishwasher.defaultLatestEndHour
            )
        ]

        for task in starterTasks {
            context.insert(task)
        }

        return starterTasks.map(\.id)
    }
}
