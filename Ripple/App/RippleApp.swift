import SwiftUI
import SwiftData

/// The main entry point for Ripple.
@main
struct RippleApp: App {
    private let dependencies = AppDependencies.live()

    var body: some Scene {
        WindowGroup {
            RootAppView(dependencies: dependencies)
                .modelContainer(dependencies.modelContainer)
        }
    }
}
