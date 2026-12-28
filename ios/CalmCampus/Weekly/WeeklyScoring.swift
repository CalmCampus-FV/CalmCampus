import Foundation

/// The four weekly questions. Never change an `id`; bump `version` when the wording changes.
struct WeeklyQuestion: Identifiable, Equatable {
    let id: String
    let version: Int
}

enum WeeklyQuestions {
    static let all: [WeeklyQuestion] = [
        WeeklyQuestion(id: "sleep", version: 1),
        WeeklyQuestion(id: "planning", version: 1),
        WeeklyQuestion(id: "energy", version: 1),
        WeeklyQuestion(id: "connection", version: 2),
    ]
    static var ids: [String] { all.map(\.id) }
}

enum WeeklyResponse: String, Codable, CaseIterable {
    case yes, no, skipped
}

/// How much support to point towards. Not a score and not a diagnosis.
enum ResultLevel: String, CaseIterable {
    case steady, notice, support, care

    /// Same thresholds as the web config: 0 steady, 1 notice, 2 support, 3 or more care.
    static func forYesCount(_ yes: Int) -> ResultLevel {
        switch yes {
        case ..<1: .steady
        case 1: .notice
        case 2: .support
        default: .care
        }
    }
}

/// One week, Monday to Sunday, as its ISO year and week number. Weeks are compared by this and never
/// by a `Date`: midnight on Monday is another moment in another time zone, so a trip would make a
/// saved week look like a different one.
struct WeekKey: Hashable, Comparable {
    let year: Int
    let week: Int

    init(year: Int, week: Int) {
        self.year = year
        self.week = week
    }

    /// The week `date` falls in, on the calendar where the person is.
    init(_ date: Date, calendar: Calendar = WeeklyScoring.isoCalendar) {
        let parts = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)
        self.init(year: parts.yearForWeekOfYear ?? 0, week: parts.weekOfYear ?? 0)
    }

    /// The week of a row saved before weeks had a key: midnight on Monday in a time zone that was not
    /// stored. Time zones run from 12 hours behind to 14 hours ahead of UTC, so 14 hours later it is
    /// Monday or early Tuesday in UTC whichever zone it was.
    init(legacyWeekStart: Date) {
        var utc = WeeklyScoring.isoCalendar
        utc.timeZone = .gmt
        self.init(legacyWeekStart.addingTimeInterval(14 * 3600), calendar: utc)
    }

    /// The Monday the week starts on, for showing a date. Never store or compare it.
    func start(calendar: Calendar = WeeklyScoring.isoCalendar) -> Date {
        calendar.date(from: DateComponents(weekday: 2, weekOfYear: week, yearForWeekOfYear: year)) ?? .distantPast
    }

    static func < (lhs: WeekKey, rhs: WeekKey) -> Bool {
        (lhs.year, lhs.week) < (rhs.year, rhs.week)
    }
}

/// One stored answer, independent of SwiftData so the rules can be unit-tested.
struct StoredAnswer: Equatable {
    let week: WeekKey
    let questionID: String
    let response: WeeklyResponse
}

struct WeekSummary: Identifiable, Equatable {
    let week: WeekKey
    let answers: [String: WeeklyResponse]
    var id: WeekKey { week }

    /// Only "yes" counts. A skipped question is never a yes.
    var yesCount: Int { answers.values.filter { $0 == .yes }.count }
    var answeredCount: Int { answers.values.filter { $0 != .skipped }.count }
    var level: ResultLevel { .forYesCount(yesCount) }
    var skippedEverything: Bool { answeredCount == 0 }
    var yesQuestionIDs: [String] { WeeklyQuestions.ids.filter { answers[$0] == .yes } }
}

enum WeeklyScoring {
    static func level(for answers: [String: WeeklyResponse]) -> ResultLevel {
        WeekSummary(week: WeekKey(year: 1, week: 1), answers: answers).level
    }

    /// Weeks run Monday to Sunday, so there is at most one check-in per week.
    static var isoCalendar: Calendar { Calendar(identifier: .iso8601) }

    /// Newest week first. Questions with no stored row are treated as skipped.
    static func summaries(from rows: [StoredAnswer]) -> [WeekSummary] {
        let grouped = Dictionary(grouping: rows, by: \.week)
        return grouped.keys.sorted(by: >).map { week in
            var answers: [String: WeeklyResponse] = [:]
            for id in WeeklyQuestions.ids { answers[id] = .skipped }
            for row in grouped[week] ?? [] where WeeklyQuestions.ids.contains(row.questionID) {
                answers[row.questionID] = row.response
            }
            return WeekSummary(week: week, answers: answers)
        }
    }
}

/// A check-in while it is being filled in. It counts as finished only once it is saved, so a failed
/// save keeps the answers on screen and can be tried again.
struct CheckinDraft {
    var answers: [String: WeeklyResponse] = [:]
    var tags: Set<WeekTag> = []
    private(set) var finished = false
    var saveFailed = false

    /// Does nothing once the week is saved, so a quick second tap cannot save it twice.
    mutating func finish(with tags: Set<WeekTag>,
                         save: ([String: WeeklyResponse], Set<WeekTag>) throws -> Void) {
        guard !finished else { return }
        do {
            try save(answers, tags)
            finished = true
        } catch {
            saveFailed = true
        }
    }
}
