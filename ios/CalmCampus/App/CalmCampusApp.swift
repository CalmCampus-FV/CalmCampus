import SwiftData
import SwiftUI

@main
struct CalmCampusApp: App {
    @Environment(\.scenePhase) private var scenePhase
    @State private var settings = AppSettings()
    @State private var health = HealthModel(provider: CalmCampusApp.healthProvider())

    init() { Theme.applyBarAppearance() }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(settings)
                .environment(health)
                .environment(\.locale, settings.language.locale)
        }
        .modelContainer(for: [WeeklyAnswer.self, WeeklyTag.self])
        .onChange(of: scenePhase) { _, phase in
            // Read again when the app comes to the front. Never asks for permission.
            // Forced, so the 60 second throttle cannot keep numbers on screen after the
            // person revoked Health access in iOS Settings while the app was in the background.
            guard phase == .active, settings.healthConnected else { return }
            Task { await health.refresh(connected: true, force: true) }
        }
    }

    /// Hosted unit tests never touch real Apple Health.
    private static func healthProvider() -> HealthSignalProvider {
        if ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil {
            return NoHealthSignals()
        }
        #if DEBUG
        if DebugScreens.exampleHealth { return ExampleHealthSignals() }
        #endif
        return HealthKitSignals()
    }
}
