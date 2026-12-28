import SwiftData
import SwiftUI
import UIKit

struct CheckinHomeView: View {
    let openSupport: () -> Void

    @Environment(AppSettings.self) private var settings
    @Environment(HealthModel.self) private var health
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @Query private var rows: [WeeklyAnswer]
    /// The day this screen shows. Kept in state so the screen is drawn again when a new week starts
    /// while the app is open or in the background; `Date.now` in `body` would not do that.
    @State private var today = Date.now
    @State private var asking = false
    @State private var showResult = false
    @State private var finished = false

    private var week: WeekKey { WeekKey(today) }

    private var thisWeek: WeekSummary? {
        WeeklyScoring.summaries(from: rows.map(\.stored)).first { $0.week == week }
    }

    var body: some View {
        NavigationStack {
            Screen(spacing: 24) {
                header
                if let summary = thisWeek { doneCard(summary) } else { startCard }
                HealthCardView()
            }
            .disclaimerFooter()
            .toolbar(.hidden, for: .navigationBar)
            .navigationTitle(settings.text(.tabCheckin))
            .navigationDestination(isPresented: $showResult) {
                if let summary = thisWeek {
                    ResultView(summary: summary, openSupport: openSupport)
                }
            }
        }
#if DEBUG
        .task { if DebugScreens.openResult, thisWeek != nil { showResult = true } }
#endif
        .fullScreenCover(isPresented: $asking, onDismiss: {
            // Show the result once the cover is gone, so the push is not lost.
            if finished { finished = false; showResult = true }
        }) {
            CheckinFlowView { answers, tags in
                try modelContext.saveWeeklyCheckin(answers, tags: tags)
                today = .now
                finished = true
                asking = false
            } onCancel: { asking = false }
            .environment(settings)
            .environment(health)
            .environment(\.locale, settings.language.locale)
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { refreshToday() }
        }
        // Midnight, and a new time zone, while the app is open.
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in
            refreshToday()
        }
    }

    private func refreshToday() {
        let now = Date.now
        // A result that is open belongs to the week that just ended: go back to the new week.
        if WeekKey(now) != week { showResult = false }
        today = now
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 12) {
            BrandMark(size: 40)
            Kicker(text: settings.text(.historyWeekOf,
                                       week.start().formatted(.dateTime.day().month(.wide).locale(settings.language.locale))))
            Spacer()
        }
        .padding(.top, 8)
    }

    private var startCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(settings.text(.homeTitle))
                .font(.ccDisplay)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(settings.text(.homeLead))
                .font(.title3)
                .foregroundStyle(Color.ccMuted)
                .fixedSize(horizontal: false, vertical: true)
            Button(settings.text(.homeStart)) { asking = true }
                .buttonStyle(.ccPrimary)
                .padding(.top, 4)
        }
    }

    private func doneCard(_ summary: WeekSummary) -> some View {
        Card(fill: .ccSageWash) {
            Image(systemName: "checkmark")
                .font(.title3.weight(.bold))
                .foregroundStyle(Color.ccOnSage)
                .frame(width: 44, height: 44)
                .background(Circle().fill(Color.ccSage))
                .accessibilityHidden(true)
            Text(settings.text(.homeDoneTitle))
                .font(.ccTitle)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(settings.text(.homeDoneBody)).fixedSize(horizontal: false, vertical: true)
            Button(settings.text(.homeViewResult)) { showResult = true }
                .buttonStyle(.ccPrimary)
            Button(settings.text(.homeRedo)) { asking = true }
                .buttonStyle(.ccQuiet)
        }
    }
}
