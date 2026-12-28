import Foundation
import SwiftData

/// One stored answer: a flat row per question per week. A skipped question is a row too.
/// All rows live on this phone only.
@Model
final class WeeklyAnswer {
    /// Midnight on that Monday where the person was. Builds up to 13 told weeks apart by it. Kept to
    /// work out the week of their rows; never compare it, use `week`.
    var weekStart: Date
    /// The ISO year and week number. 0 in rows from builds up to 13, until `migrateWeekKeys` runs.
    var isoYear: Int = 0
    var isoWeek: Int = 0
    var answeredAt: Date
    var questionID: String
    var questionVersion: Int
    var responseRaw: String

    init(week: WeekKey, question: WeeklyQuestion, response: WeeklyResponse, answeredAt: Date = .now,
         calendar: Calendar = WeeklyScoring.isoCalendar) {
        self.weekStart = week.start(calendar: calendar)
        self.isoYear = week.year
        self.isoWeek = week.week
        self.answeredAt = answeredAt
        self.questionID = question.id
        self.questionVersion = question.version
        self.responseRaw = response.rawValue
    }

    /// Also right for a row that was not migrated yet.
    var week: WeekKey {
        isoYear == 0 ? WeekKey(legacyWeekStart: weekStart) : WeekKey(year: isoYear, week: isoWeek)
    }
    var response: WeeklyResponse { WeeklyResponse(rawValue: responseRaw) ?? .skipped }
    var stored: StoredAnswer { StoredAnswer(week: week, questionID: questionID, response: response) }
}

extension ModelContext {
    /// Saves a check-in for the week containing `date`, with the optional marks of what shaped
    /// it. A redo replaces that week, marks included, so there is never more than one entry per
    /// week. Missing answers are stored as skipped. When saving fails nothing changes: the week that
    /// was there before stays, and the error reaches the caller.
    @discardableResult
    func saveWeeklyCheckin(_ answers: [String: WeeklyResponse], tags: Set<WeekTag> = [], on date: Date = .now,
                           calendar: Calendar = WeeklyScoring.isoCalendar) throws -> WeekKey {
        try migrateWeekKeys()
        let key = WeekKey(date, calendar: calendar)
        let year = key.year
        let week = key.week
        try saveOrRollBack {
            for old in try fetch(FetchDescriptor<WeeklyAnswer>(
                predicate: #Predicate { $0.isoYear == year && $0.isoWeek == week })) {
                delete(old)
            }
            for old in try fetch(FetchDescriptor<WeeklyTag>(
                predicate: #Predicate { $0.isoYear == year && $0.isoWeek == week })) {
                delete(old)
            }
            for tag in WeekTag.sorted(tags) {
                insert(WeeklyTag(week: key, tag: tag, calendar: calendar))
            }
            for question in WeeklyQuestions.all {
                insert(WeeklyAnswer(week: key, question: question, response: answers[question.id] ?? .skipped,
                                    answeredAt: date, calendar: calendar))
            }
        }
        return key
    }

    /// Gives rows from builds up to 13 their week number. Someone who checked in again after changing
    /// time zone could have the same week twice: the newest check-in stays, with its own marks.
    /// Does nothing once every row has a week number.
    func migrateWeekKeys() throws {
        let unkeyedAnswers = try fetchCount(FetchDescriptor<WeeklyAnswer>(predicate: #Predicate { $0.isoYear == 0 }))
        let unkeyedTags = try fetchCount(FetchDescriptor<WeeklyTag>(predicate: #Predicate { $0.isoYear == 0 }))
        guard unkeyedAnswers + unkeyedTags > 0 else { return }
        try saveOrRollBack {
            var keptStart: [WeekKey: Date] = [:]
            let answers = try fetch(FetchDescriptor<WeeklyAnswer>())
            for (week, rows) in Dictionary(grouping: answers, by: { $0.week }) {
                guard let newest = rows.max(by: { $0.answeredAt < $1.answeredAt }) else { continue }
                let start = newest.weekStart
                keptStart[week] = start
                for row in rows {
                    if row.weekStart == start {
                        row.isoYear = week.year
                        row.isoWeek = week.week
                    } else {
                        delete(row)
                    }
                }
            }
            for tag in try fetch(FetchDescriptor<WeeklyTag>()) {
                let week = tag.week
                if let start = keptStart[week], tag.weekStart != start {
                    delete(tag)
                } else {
                    tag.isoYear = week.year
                    tag.isoWeek = week.week
                }
            }
        }
    }

    /// Saves the changes, or takes all of them back and passes the error on.
    private func saveOrRollBack(_ changes: () throws -> Void) throws {
        do {
            try changes()
            try save()
        } catch {
            rollback()
            throw error
        }
    }

    func deleteAllWeeklyData() throws {
        try delete(model: WeeklyAnswer.self)
        try delete(model: WeeklyTag.self)
        try save()
    }
}
