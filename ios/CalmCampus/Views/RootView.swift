import SwiftData
import SwiftUI

struct RootView: View {
    enum Tab: Hashable { case checkin, weeks, support, about }

    @Environment(AppSettings.self) private var settings
    @State private var tab: Tab = .checkin
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        #if DEBUG
        if let screen = DebugScreens.screen {
            DebugScreenView(screen: screen).tint(Color.ccSage)
        } else {
            app
        }
        #else
        app
        #endif
    }

    @ViewBuilder private var app: some View {
        if settings.welcomeSeen {
            TabView(selection: $tab) {
                CheckinHomeView(openSupport: { tab = .support })
                    .tabItem { Label(settings.text(.tabCheckin), systemImage: "checkmark.circle") }
                    .tag(Tab.checkin)
                HistoryView(openSupport: { tab = .support })
                    .tabItem { Label(settings.text(.tabWeeks), systemImage: "calendar") }
                    .tag(Tab.weeks)
                SupportView()
                    .tabItem { Label(settings.text(.tabSupport), systemImage: "heart.text.square") }
                    .tag(Tab.support)
                AboutView()
                    .tabItem { Label(settings.text(.tabAbout), systemImage: "info.circle") }
                    .tag(Tab.about)
            }
            .tint(Color.ccSage)
            .onAppear(perform: migrateWeeks)
            #if DEBUG
            .onAppear {
                if let debugTab = DebugScreens.tab { tab = debugTab }
                DebugScreens.addExampleWeeks(to: modelContext)
            }
            #endif
            .onChange(of: settings.language) { _, language in
                // Keep an existing reminder in the newly chosen language.
                guard settings.reminderEnabled else { return }
                Task { await ReminderScheduler.schedule(language: language) }
            }
        } else {
            WelcomeView().tint(Color.ccSage)
        }
    }

    private func migrateWeeks() {
        do {
            try modelContext.migrateWeekKeys()
        } catch {
            // Nothing is lost: `week` still works for these rows, and the migration runs again at the
            // next launch and before the next check-in is saved.
        }
    }
}

#if DEBUG
private struct DebugScreenView: View {
    let screen: String

    var body: some View {
        switch screen {
        case "flow":
            CheckinFlowView(onFinish: { _, _ in }, onCancel: {})
        case "tags":
            CheckinFlowView(onFinish: { _, _ in }, onCancel: {}, startOnTags: true)
        case "result", "resultcare":
            let week = WeekKey(.now)
            let care = screen == "resultcare"
            NavigationStack {
                ResultView(summary: WeeklyScoring.summaries(from: [
                    StoredAnswer(week: week, questionID: "sleep", response: .yes),
                    StoredAnswer(week: week, questionID: "energy", response: .yes),
                    StoredAnswer(week: week, questionID: "planning", response: care ? .yes : .no),
                    StoredAnswer(week: week, questionID: "connection", response: .no),
                ])[0], openSupport: {})
            }
        case "health":
            NavigationStack { Screen { HealthCardView() }.disclaimerFooter() }
        default:
            NavigationStack { WelcomeHealthStep() }
        }
    }
}
#endif
