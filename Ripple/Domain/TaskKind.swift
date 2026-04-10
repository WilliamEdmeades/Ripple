import Foundation

/// A small set of task presets used to seed icons and default durations.
enum TaskKind: String, CaseIterable, Codable, Identifiable, Sendable {
    case chargeDevices
    case laundry
    case dishwasher
    case generalTask

    var id: String { rawValue }

    var defaultName: String {
        switch self {
        case .chargeDevices:
            "Charge Devices"
        case .laundry:
            "Laundry"
        case .dishwasher:
            "Dishwasher"
        case .generalTask:
            "Custom Task"
        }
    }

    var defaultIconSystemName: String {
        switch self {
        case .chargeDevices:
            "powerplug"
        case .laundry:
            "washer"
        case .dishwasher:
            "fork.knife"
        case .generalTask:
            "checklist"
        }
    }

    var defaultDurationMinutes: Int {
        switch self {
        case .chargeDevices:
            60
        case .laundry:
            90
        case .dishwasher:
            120
        case .generalTask:
            60
        }
    }

    var defaultEarliestStartHour: Int {
        switch self {
        case .chargeDevices:
            19
        case .laundry:
            7
        case .dishwasher:
            19
        case .generalTask:
            8
        }
    }

    var defaultLatestEndHour: Int {
        switch self {
        case .chargeDevices:
            8
        case .laundry:
            22
        case .dishwasher:
            7
        case .generalTask:
            20
        }
    }
}
