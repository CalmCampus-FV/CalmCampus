import Foundation
import SwiftData

/// What shaped a week, as the person marked it after the four questions. Optional, never part of
/// the result: it only explains a week, next to the Apple Health numbers and in My weeks.
enum WeekTag: String, CaseIterable, Identifiable, Hashable {
    case exams, ill, travelled, social
    /// Stands alone: picking it clears the others, and picking another clears it.
    case nothing

    var id: String { rawValue }

    var label: S {
        switch self {
        case .exams: .tagExams
        case .ill: .tagIll
        case .travelled: .tagTravelled
        case .social: .tagSocial
        case .nothing: .tagNothing
        }
    }

    var symbol: String {
        switch self {
        case .exams: "book.closed"
        case .ill: "bandage"
        case .travelled: "suitcase"
        case .social: "person.3"
        case .nothing: "minus.circle"
        }
    }

    /// The selection after tapping `tag`: "nothing special" never sits next to another mark.
    static func toggling(_ tag: WeekTag, in selection: Set<WeekTag>) -> Set<WeekTag> {
        if selection.contains(tag) { return selection.subtracting([tag]) }
        if tag == .nothing { return [.nothing] }
        return selection.subtracting([.nothing]).union([tag])
    }

    /// "Travelled, a big social event": the first mark as written, the others in lower case, so a
    /// list reads as one phrase in every language.
    static func list(_ tags: [WeekTag], language: AppLanguage) -> String {
        tags.enumerated().map { index, tag in
            let text = tag.label.text(language)
            return index == 0 ? text : text.prefix(1).lowercased(with: language.locale) + text.dropFirst()
        }.joined(separator: ", ")
    }

    /// In display order.
    static func sorted(_ tags: some Sequence<WeekTag>) -> [WeekTag] {
        let set = Set(tags)
        return allCases.filter(set.contains)
    }
}

/// One stored mark: a row per tag per week. All rows live on this phone only.
@Model
final class WeeklyTag {
    /// As in `WeeklyAnswer`: only for rows from builds up to 13. Use `week`.
    var weekStart: Date
    var isoYear: Int = 0
    var isoWeek: Int = 0
    var tagID: String

    init(week: WeekKey, tag: WeekTag, calendar: Calendar = WeeklyScoring.isoCalendar) {
        self.weekStart = week.start(calendar: calendar)
        self.isoYear = week.year
        self.isoWeek = week.week
        self.tagID = tag.rawValue
    }

    var week: WeekKey {
        isoYear == 0 ? WeekKey(legacyWeekStart: weekStart) : WeekKey(year: isoYear, week: isoWeek)
    }
    var tag: WeekTag? { WeekTag(rawValue: tagID) }
}

extension WeeklyTag {
    /// The marks of one week, in display order.
    static func tags(_ rows: [WeeklyTag], week: WeekKey) -> [WeekTag] {
        WeekTag.sorted(rows.filter { $0.week == week }.compactMap(\.tag))
    }

    /// The marks that can explain the 7 days starting at `windowStart`, leaving out "nothing
    /// special": those of every check-in week overlapping those days, and of the week right after
    /// them, because a check-in asks about the past week. The Health window ends yesterday, so
    /// that is the current week's check-in.
    static func tags(_ rows: [WeeklyTag], overlapping windowStart: Date, days: Int = 7,
                     calendar: Calendar = WeeklyScoring.isoCalendar) -> [WeekTag] {
        guard let windowEnd = calendar.date(byAdding: .day, value: days, to: windowStart) else { return [] }
        let tags = rows.filter { row in
            let weekStart = row.week.start(calendar: calendar)
            guard let weekEnd = calendar.date(byAdding: .day, value: 7, to: weekStart) else { return false }
            return weekStart <= windowEnd && weekEnd > windowStart
        }.compactMap(\.tag)
        return WeekTag.sorted(tags).filter { $0 != .nothing }
    }
}
