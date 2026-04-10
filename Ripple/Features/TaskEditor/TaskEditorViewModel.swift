import Foundation
import Observation
import SwiftData

/// Manages the create and edit form for a saved household task.
@MainActor
@Observable
final class TaskEditorViewModel {
    /// The supported icon choices shown in the editor.
    enum IconOption: String, CaseIterable, Identifiable {
        case iphone
        case laptopcomputer
        case gamecontroller
        case powerplug
        case washer
        case forkKnife = "fork.knife"
        case car = "car"
        case checklist

        var id: String { rawValue }

        var label: String {
            switch self {
            case .iphone:
                "iPhone"
            case .laptopcomputer:
                "Laptop"
            case .gamecontroller:
                "Controller"
            case .powerplug:
                "Charging"
            case .washer:
                "Laundry"
            case .forkKnife:
                "Dishwasher"
            case .car:
                "Car"
            case .checklist:
                "Custom"
            }
        }
    }

    static let durationOptions = [30, 45, 60, 90, 120, 180, 240]
    static let hourOptions = Array(0...23)

    var selectedPreset: TaskKind?
    var name: String
    var iconSystemName: String
    var durationMinutes: Int
    var earliestStartHour: Int
    var latestEndHour: Int
    var isFavorite: Bool
    var errorMessage: String?

    private let destination: TaskEditorDestination
    private let modelContainer: ModelContainer

    init(
        destination: TaskEditorDestination,
        modelContainer: ModelContainer
    ) {
        self.destination = destination
        self.modelContainer = modelContainer

        switch destination {
        case .create:
            selectedPreset = nil
            name = ""
            iconSystemName = IconOption.checklist.rawValue
            durationMinutes = 60
            earliestStartHour = 8
            latestEndHour = 20
            isFavorite = false
        case let .edit(taskID):
            do {
                let context = ModelContext(modelContainer)
                guard let task = try context.fetchSavedTask(id: taskID) else {
                    selectedPreset = nil
                    name = ""
                    iconSystemName = IconOption.checklist.rawValue
                    durationMinutes = 60
                    earliestStartHour = 8
                    latestEndHour = 20
                    isFavorite = false
                    errorMessage = "Ripple could not find that task."
                    return
                }

                selectedPreset = Self.inferredPreset(for: task)
                name = task.name
                iconSystemName = task.iconSystemName
                durationMinutes = task.durationMinutes
                earliestStartHour = task.earliestStartHour
                latestEndHour = task.latestEndHour
                isFavorite = task.isFavorite
            } catch {
                selectedPreset = nil
                name = ""
                iconSystemName = IconOption.checklist.rawValue
                durationMinutes = 60
                earliestStartHour = 8
                latestEndHour = 20
                isFavorite = false
                errorMessage = error.localizedDescription
            }
        }
    }

    var showsTemplatePicker: Bool {
        if case .create = destination {
            true
        } else {
            false
        }
    }

    var title: String {
        switch destination {
        case .create:
            "New Task"
        case .edit:
            "Edit Task"
        }
    }

    var saveButtonTitle: String {
        switch destination {
        case .create:
            "Add"
        case .edit:
            "Save"
        }
    }

    var canSave: Bool {
        name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
    }

    var templateFooterText: String {
        "Templates are optional. They fill in the form for you, and you can still change everything below."
    }

    var taskFooterText: String {
        "Use a short, specific name like \"MacBook Charging\" or \"Evening Laundry\"."
    }

    var allowedHoursFooterText: String {
        let timeRange = if earliestStartHour <= latestEndHour {
            "between \(hourLabel(for: earliestStartHour)) and \(hourLabel(for: latestEndHour))"
        } else {
            "from \(hourLabel(for: earliestStartHour)) into \(hourLabel(for: latestEndHour))"
        }

        return "Ripple will look for \(durationLabel(for: durationMinutes).lowercased()) windows \(timeRange)."
    }

    var favoriteFooterText: String {
        "Your favorite task appears first on Home."
    }

    func applyPreset(_ preset: TaskKind?) {
        selectedPreset = preset
        guard let preset else {
            return
        }

        name = preset.defaultName
        iconSystemName = preset.defaultIconSystemName
        durationMinutes = preset.defaultDurationMinutes
        earliestStartHour = preset.defaultEarliestStartHour
        latestEndHour = preset.defaultLatestEndHour
    }

    func save() -> Bool {
        errorMessage = nil

        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmedName.isEmpty == false else {
            errorMessage = "Give this task a name."
            return false
        }

        do {
            let context = ModelContext(modelContainer)
            let currentDate = Date.now
            let settings = try context.fetchUserSettings()
            let task = try resolveTask(in: context)

            task.name = trimmedName
            task.iconSystemName = iconSystemName
            task.durationMinutes = durationMinutes
            task.earliestStartHour = earliestStartHour
            task.latestEndHour = latestEndHour
            task.isFavorite = isFavorite
            task.updatedAt = currentDate

            if task.modelContext == nil {
                task.createdAt = currentDate
                context.insert(task)
            }

            try updateFavoriteState(
                for: task,
                settings: settings,
                context: context
            )
            try context.save()
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    func durationLabel(for minutes: Int) -> String {
        if minutes % 60 == 0 {
            let hours = minutes / 60
            return hours == 1 ? "1 hour" : "\(hours) hours"
        }

        return "\(minutes) minutes"
    }

    func hourLabel(for hour: Int) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeStyle = .short
        formatter.dateStyle = .none

        let calendar = Calendar.current
        let date = calendar.date(
            from: DateComponents(
                calendar: calendar,
                year: 2026,
                month: 1,
                day: 1,
                hour: hour
            )
        ) ?? .now

        return formatter.string(from: date)
    }

    private func resolveTask(in context: ModelContext) throws -> SavedTask {
        switch destination {
        case .create:
            return SavedTask(
                name: name,
                iconSystemName: iconSystemName,
                durationMinutes: durationMinutes,
                earliestStartHour: earliestStartHour,
                latestEndHour: latestEndHour,
                isFavorite: isFavorite
            )
        case let .edit(taskID):
            guard let task = try context.fetchSavedTask(id: taskID) else {
                throw NSError(
                    domain: "Ripple.TaskEditor",
                    code: 1,
                    userInfo: [NSLocalizedDescriptionKey: "Ripple could not find that task."]
                )
            }
            return task
        }
    }

    private func updateFavoriteState(
        for task: SavedTask,
        settings: UserSettings?,
        context: ModelContext
    ) throws {
        let allTasks = try context.fetchSavedTasks()

        if isFavorite {
            for existingTask in allTasks where existingTask.id != task.id && existingTask.isFavorite {
                existingTask.isFavorite = false
            }
            settings?.preferredHomeTaskID = task.id
            return
        }

        guard settings?.preferredHomeTaskID == task.id else {
            return
        }

        if let replacement = allTasks.first(where: { $0.id != task.id && $0.isFavorite }) {
            settings?.preferredHomeTaskID = replacement.id
        } else {
            settings?.preferredHomeTaskID = nil
        }
    }

    private static func inferredPreset(for task: SavedTask) -> TaskKind {
        TaskKind.allCases.first { preset in
            preset.defaultName == task.name || preset.defaultIconSystemName == task.iconSystemName
        } ?? .generalTask
    }
}
