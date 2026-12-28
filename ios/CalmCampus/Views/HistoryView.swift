import SwiftData
import SwiftUI

struct HistoryView: View {
    let openSupport: () -> Void

    @Environment(AppSettings.self) private var settings
    @Query private var rows: [WeeklyAnswer]
    @Query private var tagRows: [WeeklyTag]

    var body: some View {
        let weeks = WeeklyScoring.summaries(from: rows.map(\.stored))
        NavigationStack {
            Screen(spacing: 12) {
                if weeks.isEmpty {
                    VStack(spacing: 16) {
                        BrandMark(size: 64).opacity(0.8)
                        Text(settings.text(.historyEmpty))
                            .multilineTextAlignment(.center)
                            .foregroundStyle(Color.ccMuted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 60)
                } else {
                    ForEach(weeks) { week in
                        NavigationLink {
                            ResultView(summary: week, openSupport: openSupport)
                        } label: {
                            WeekRow(week: week, tags: WeeklyTag.tags(tagRows, week: week.week))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .disclaimerFooter()
            .navigationTitle(settings.text(.historyTitle))
        }
    }
}

private struct WeekRow: View {
    let week: WeekSummary
    let tags: [WeekTag]
    @Environment(AppSettings.self) private var settings

    var body: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 8) {
                Text(settings.text(.historyWeekOf,
                                   week.week.start().formatted(.dateTime.day().month(.wide).locale(settings.language.locale))))
                    .font(.ccTitle3)
                if week.skippedEverything {
                    Text(settings.text(.historySkipped)).font(.subheadline).foregroundStyle(Color.ccMuted)
                } else {
                    LevelPill(level: week.level)
                }
                if !tags.isEmpty {
                    Text(WeekTag.list(tags, language: settings.language))
                        .font(.subheadline)
                        .foregroundStyle(Color.ccMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Color.ccMuted)
                .accessibilityHidden(true)
        }
        .padding(Theme.padding)
        .background(RoundedRectangle(cornerRadius: Theme.corner, style: .continuous).fill(Color.ccCard))
        .overlay(RoundedRectangle(cornerRadius: Theme.corner, style: .continuous).strokeBorder(Color.ccLine))
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityHint(settings.text(.historyOpen))
    }
}
