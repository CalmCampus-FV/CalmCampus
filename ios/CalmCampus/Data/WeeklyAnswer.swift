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

/// What one week holds, as plain values that stay the same whatever happens to the stored rows.
private struct WeekContents: Equatable {
    struct Answer: Equatable {
        let question: WeeklyQuestion
        let response: WeeklyResponse
        let answeredAt: Date
    }

    let answers: [Answer]
    let tags: [WeekTag]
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
        let before = try contents(of: key)
        let after = WeekContents(answers: WeeklyQuestions.all.map {
            WeekContents.Answer(question: $0, response: answers[$0.id] ?? .skipped, answeredAt: date)
        }, tags: WeekTag.sorted(tags))
        do {
            try saveOrRollBack { try replaceContents(of: key, with: after, calendar: calendar) }
        } catch {
            restore(before, to: key, calendar: calendar)
            throw error
        }
        return key
    }

    private func answerRows(of key: WeekKey) throws -> [WeeklyAnswer] {
        let year = key.year
        let week = key.week
        return try fetch(FetchDescriptor<WeeklyAnswer>(
            predicate: #Predicate { $0.isoYear == year && $0.isoWeek == week }))
    }

    private func tagRows(of key: WeekKey) throws -> [WeeklyTag] {
        let year = key.year
        let week = key.week
        return try fetch(FetchDescriptor<WeeklyTag>(
            predicate: #Predicate { $0.isoYear == year && $0.isoWeek == week }))
    }

    private func contents(of key: WeekKey) throws -> WeekContents {
        let answers = try answerRows(of: key).map {
            WeekContents.Answer(question: WeeklyQuestion(id: $0.questionID, version: $0.questionVersion),
                                response: $0.response, answeredAt: $0.answeredAt)
        }
        return WeekContents(answers: answers.sorted { ($0.question.id, $0.answeredAt) < ($1.question.id, $1.answeredAt) },
                            tags: try tagRows(of: key).compactMap(\.tag).sorted { $0.rawValue < $1.rawValue })
    }

    private func replaceContents(of key: WeekKey, with contents: WeekContents, calendar: Calendar) throws {
        for old in try answerRows(of: key) { delete(old) }
        for old in try tagRows(of: key) { delete(old) }
        for tag in contents.tags {
            insert(WeeklyTag(week: key, tag: tag, calendar: calendar))
        }
        for answer in contents.answers {
            insert(WeeklyAnswer(week: key, question: answer.question, response: answer.response,
                                answeredAt: answer.answeredAt, calendar: calendar))
        }
    }

    /// Puts a week back after a failed save. On iOS 18 `rollback()` can leave the new rows in the
    /// context after a save that threw, so the app would show answers that were never stored. Does
    /// nothing where the rollback worked.
    private func restore(_ before: WeekContents, to key: WeekKey, calendar: Calendar) {
        do {
            guard try contents(of: key) != before else { return }
            try replaceContents(of: key, with: before, calendar: calendar)
        } catch {
            // Reading failed as well. The caller already gets the error of the save itself.
        }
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
