import Foundation
import SwiftData

/// A persisted flexible household task.
@Model
final class SavedTask {
    @Attribute(.unique) var id: UUID
    var name: String
    var iconSystemName: String
    var durationMinutes: Int
    /// Stored in local 24-hour time. `9` means the task can start at or after 09:00.
    var earliestStartHour: Int
    /// Stored in local 24-hour time. `22` means the task should finish by 22:00.
    var latestEndHour: Int
    var isFavorite: Bool
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        iconSystemName: String,
        durationMinutes: Int,
        earliestStartHour: Int,
        latestEndHour: Int,
        isFavorite: Bool = false,
        createdAt: Date = .now,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.name = name
        self.iconSystemName = iconSystemName
        self.durationMinutes = durationMinutes
        self.earliestStartHour = earliestStartHour
        self.latestEndHour = latestEndHour
        self.isFavorite = isFavorite
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
