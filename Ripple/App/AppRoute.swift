import Foundation

/// The create or edit destinations supported by the task editor flow.
enum TaskEditorDestination: Hashable {
    case create
    case edit(UUID)
}

/// The navigable routes in the Ripple app shell.
enum AppRoute: Hashable {
    case taskDetail(UUID)
    case taskEditor(TaskEditorDestination)
    case settings
}
