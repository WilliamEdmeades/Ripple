import Foundation

extension SavedTask {
    var flexibleTask: FlexibleTask {
        FlexibleTask(
            id: id,
            name: name,
            iconSystemName: iconSystemName,
            durationMinutes: durationMinutes,
            earliestStartHour: earliestStartHour,
            latestEndHour: latestEndHour
        )
    }
}
