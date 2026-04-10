import SwiftData
import SwiftUI

/// The root container that decides whether setup or the home screen should be shown.
struct RootAppView: View {
    @Query private var settings: [UserSettings]
    @State private var path = NavigationPath()
    private let dependencies: AppDependencies

    init(dependencies: AppDependencies) {
        self.dependencies = dependencies
    }

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                if settings.isEmpty {
                    SetupView(
                        viewModel: SetupViewModel(
                            modelContainer: dependencies.modelContainer,
                            apiClient: dependencies.apiClient
                        )
                    )
                } else {
                    HomeView(
                        viewModel: HomeViewModel(
                            modelContainer: dependencies.modelContainer,
                            repository: dependencies.forecastRepository,
                            recommendationEngine: dependencies.recommendationEngine
                        ),
                        openTaskDetail: { taskID in
                            path.append(AppRoute.taskDetail(taskID))
                        },
                        openTaskEditor: {
                            path.append(AppRoute.taskEditor(.create))
                        },
                        openSettings: {
                            path.append(AppRoute.settings)
                        }
                    )
                }
            }
            .navigationDestination(for: AppRoute.self) { route in
                switch route {
                case let .taskDetail(taskID):
                    TaskDetailView(
                        viewModel: TaskDetailViewModel(
                            taskID: taskID,
                            modelContainer: dependencies.modelContainer,
                            repository: dependencies.forecastRepository,
                            recommendationEngine: dependencies.recommendationEngine
                        ),
                        openTaskEditor: {
                            path.append(AppRoute.taskEditor(.edit(taskID)))
                        }
                    )
                case let .taskEditor(destination):
                    TaskEditorView(
                        viewModel: TaskEditorViewModel(
                            destination: destination,
                            modelContainer: dependencies.modelContainer
                        )
                    )
                case .settings:
                    SettingsView(
                        viewModel: SettingsViewModel(
                            modelContainer: dependencies.modelContainer,
                            apiClient: dependencies.apiClient,
                            repository: dependencies.forecastRepository
                        )
                    )
                }
            }
        }
    }
}
