import Foundation
import SwiftData

extension ModelContext {
    /// Returns the single user settings record used by Ripple, if one exists.
    func fetchUserSettings() throws -> UserSettings? {
        var descriptor = FetchDescriptor<UserSettings>()
        descriptor.fetchLimit = 1
        return try fetch(descriptor).first
    }

    /// Returns all saved tasks in the order the home screen should show them.
    func fetchSavedTasks() throws -> [SavedTask] {
        let descriptor = FetchDescriptor<SavedTask>(
            sortBy: [SortDescriptor(\.updatedAt, order: .reverse)]
        )

        return try fetch(descriptor).sorted { lhs, rhs in
            if lhs.isFavorite != rhs.isFavorite {
                return lhs.isFavorite && rhs.isFavorite == false
            }

            return lhs.updatedAt > rhs.updatedAt
        }
    }

    /// Returns the saved task matching the supplied id, if it exists.
    func fetchSavedTask(id: UUID) throws -> SavedTask? {
        var descriptor = FetchDescriptor<SavedTask>(
            predicate: #Predicate { task in
                task.id == id
            }
        )
        descriptor.fetchLimit = 1
        return try fetch(descriptor).first
    }
}
