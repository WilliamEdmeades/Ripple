import SwiftData
import Testing
@testable import Ripple

@Suite("Task Editor View Model")
@MainActor
struct TaskEditorViewModelTests {
    @Test("create mode starts without a template and leaves the task name blank")
    func createModeStartsBlank() throws {
        let container = try TestModelContainer.make()
        let viewModel = TaskEditorViewModel(
            destination: .create,
            modelContainer: container
        )

        #expect(viewModel.selectedPreset == nil)
        #expect(viewModel.name.isEmpty)
        #expect(viewModel.iconSystemName == "checklist")
    }

    @Test("save rejects blank task names")
    func saveRejectsBlankTaskNames() throws {
        let container = try TestModelContainer.make()
        let viewModel = TaskEditorViewModel(
            destination: .create,
            modelContainer: container
        )

        viewModel.name = "   "

        #expect(viewModel.save() == false)
        #expect(viewModel.errorMessage == "Give this task a name.")

        let context = ModelContext(container)
        let tasks = try context.fetchSavedTasks()
        #expect(tasks.isEmpty)
    }

    @Test("save trims the task name and updates the favorite task preference")
    func saveTrimsNameAndUpdatesFavoritePreference() throws {
        let container = try TestModelContainer.make()
        let context = ModelContext(container)
        let existingFavorite = SavedTask(
            name: "Charge Devices",
            iconSystemName: "powerplug",
            durationMinutes: 60,
            earliestStartHour: 7,
            latestEndHour: 22,
            isFavorite: true
        )
        let settings = UserSettings(
            outwardPostcode: "M1",
            displayRegionName: "North West England",
            preferredHomeTaskID: existingFavorite.id
        )
        context.insert(existingFavorite)
        context.insert(settings)
        try context.save()

        let viewModel = TaskEditorViewModel(
            destination: .create,
            modelContainer: container
        )
        viewModel.name = " Evening Laundry "
        viewModel.iconSystemName = "washer"
        viewModel.durationMinutes = 90
        viewModel.earliestStartHour = 7
        viewModel.latestEndHour = 22
        viewModel.isFavorite = true

        #expect(viewModel.save())

        let refreshedContext = ModelContext(container)
        let tasks = try refreshedContext.fetchSavedTasks()
        let savedTask = try #require(tasks.first(where: { $0.name == "Evening Laundry" }))
        let savedSettings = try #require(refreshedContext.fetchUserSettings())
        let updatedExistingFavorite = try #require(refreshedContext.fetchSavedTask(id: existingFavorite.id))

        #expect(savedTask.isFavorite)
        #expect(savedTask.name == "Evening Laundry")
        #expect(updatedExistingFavorite.isFavorite == false)
        #expect(savedSettings.preferredHomeTaskID == savedTask.id)
    }
}
