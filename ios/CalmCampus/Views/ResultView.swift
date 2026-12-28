import SwiftData
import SwiftUI

/// A pointer to support. It never shows a count, a grade or a mark.
struct ResultView: View {
    let summary: WeekSummary
    let openSupport: () -> Void

    @Environment(AppSettings.self) private var settings
    /// What the person marked as shaping this week. Shown only; never part of the result.
    /// A plain query, filtered below: a query built in `init` from the summary made SwiftUI
    /// rebuild this screen without end when it was pushed from the home screen (build 8 hang).
    @Query private var tagRows: [WeeklyTag]

    private var tags: [WeekTag] { WeeklyTag.tags(tagRows, week: summary.week) }

    /// The chosen institution's service that fits this result best.
    private var institutionService: SupportService? {
        guard let institution = settings.institution else { return nil }
        let id = institution.serviceForLevel[summary.level.rawValue]
        return institution.services.first { $0.id == id } ?? institution.services.first
    }

    var body: some View {
        Screen(spacing: 20) {
            Spacer(minLength: 0).frame(height: 4)
            if summary.skippedEverything {
                Card {
                    Text(settings.text(.resultAllSkipped)).fixedSize(horizontal: false, vertical: true)
                }
            } else {
                Card(fill: summary.level.wash) {
                    LevelPill(level: summary.level)
                    Text(settings.text(summary.level.title))
                        .font(.ccTitle)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    Text(settings.text(summary.level.body)).fixedSize(horizontal: false, vertical: true)
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text(settings.text(.resultNoticedHeading)).font(.ccTitle3).accessibilityAddTraits(.isHeader)
                    Card {
                        if summary.yesQuestionIDs.isEmpty {
                            Text(settings.text(.resultNoneNoticed)).foregroundStyle(Color.ccMuted)
                        } else {
                            ForEach(summary.yesQuestionIDs, id: \.self) { id in
                                HStack(alignment: .firstTextBaseline, spacing: 10) {
                                    Circle().fill(Color.ccSage).frame(width: 8, height: 8).accessibilityHidden(true)
                                    Text(settings.text(WeeklyQuestions.noticed(id)))
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                        }
                    }
                }
            }

            if !tags.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    Text(settings.text(.tagsHeading)).font(.ccTitle3).accessibilityAddTraits(.isHeader)
                    Card { TagList(tags: tags) }
                }
            }

            VStack(alignment: .leading, spacing: 12) {
                Text(settings.text(.resultNextHeading)).font(.ccTitle3).accessibilityAddTraits(.isHeader)
                if summary.level == .steady {
                    Text(settings.text(.steadyNext)).fixedSize(horizontal: false, vertical: true)
                }
                Button(action: openSupport) {
                    Label(settings.text(.seeSupport), systemImage: "heart.text.square")
                }
                .buttonStyle(.ccPrimary)
            }

            if summary.level != .steady, !summary.skippedEverything, let service = institutionService {
                VStack(alignment: .leading, spacing: 12) {
                    Text(settings.text(.resultInstitutionHeading)).font(.ccTitle3).accessibilityAddTraits(.isHeader)
                    ServiceCard(service: service)
                }
            }

            if summary.level == .care {
                VStack(alignment: .leading, spacing: 12) {
                    Text(settings.text(.careLineHeading)).font(.ccTitle3).accessibilityAddTraits(.isHeader)
                    if let line = settings.firstHelpLine {
                        HelpLineCard(line: line)
                    } else {
                        OtherCountryCard()
                    }
                }
            }

            Label(settings.text(.saved), systemImage: "iphone")
                .font(.footnote)
                .foregroundStyle(Color.ccMuted)
        }
        .disclaimerFooter()
        .navigationTitle(settings.text(.resultKicker))
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// The marks of what shaped a week, one per line with its symbol.
struct TagList: View {
    let tags: [WeekTag]
    @Environment(AppSettings.self) private var settings

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(tags) { tag in
                Label(settings.text(tag.label), systemImage: tag.symbol)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
