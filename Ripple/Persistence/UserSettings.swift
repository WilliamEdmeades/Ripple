import Foundation
import SwiftData

/// A small persisted settings record for the current user on this device.
@Model
final class UserSettings {
    @Attribute(.unique) var id: UUID
    var outwardPostcode: String
    var displayRegionName: String
    /// When set, this overrides the system motion preference for local app behavior.
    var reducedMotionOverride: Bool?
    /// Stores the preferred task id without adding a SwiftData relationship.
    var preferredHomeTaskID: UUID?

    init(
        id: UUID = UUID(),
        outwardPostcode: String,
        displayRegionName: String,
        reducedMotionOverride: Bool? = nil,
        preferredHomeTaskID: UUID? = nil
    ) {
        self.id = id
        self.outwardPostcode = outwardPostcode
        self.displayRegionName = displayRegionName
        self.reducedMotionOverride = reducedMotionOverride
        self.preferredHomeTaskID = preferredHomeTaskID
    }
}
