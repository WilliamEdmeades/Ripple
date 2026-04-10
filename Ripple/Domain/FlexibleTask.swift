import Foundation

/// A domain representation of a flexible household task used by the recommendation engine.
struct FlexibleTask: Codable, Hashable, Identifiable, Sendable {
    let id: UUID
    let name: String
    let iconSystemName: String
    let durationMinutes: Int
    /// Stored in local 24-hour time. `9` means the task can start at or after 09:00.
    let earliestStartHour: Int
    /// Stored in local 24-hour time. `22` means the task should finish by 22:00.
    let latestEndHour: Int
}
