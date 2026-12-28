import XCTest
@testable import CalmCampus

final class WeeklyScoringTests: XCTestCase {
    private func answers(_ yes: Int, skipped: Int = 0) -> [String: WeeklyResponse] {
        var result: [String: WeeklyResponse] = [:]
        for (i, id) in WeeklyQuestions.ids.enumerated() {
            if i < yes { result[id] = .yes } else if i >= WeeklyQuestions.ids.count - skipped { result[id] = .skipped } else { result[id] = .no }
        }
        return result
    }

    func testQuestionIDsMatchTheWebPreview() {
        XCTAssertEqual(WeeklyQuestions.ids, ["sleep", "planning", "energy", "connection"])
    }

    func testThresholdsMatchTheWebConfig() {
        XCTAssertEqual(ResultLevel.forYesCount(0), .steady)
        XCTAssertEqual(ResultLevel.forYesCount(1), .notice)
        XCTAssertEqual(ResultLevel.forYesCount(2), .support)
        XCTAssertEqual(ResultLevel.forYesCount(3), .care)
        XCTAssertEqual(ResultLevel.forYesCount(4), .care)
    }

    func testOnlyYesAnswersCount() {
        XCTAssertEqual(WeeklyScoring.level(for: answers(0)), .steady)
        XCTAssertEqual(WeeklyScoring.level(for: answers(2)), .support)
        XCTAssertEqual(WeeklyScoring.level(for: answers(4)), .care)
    }

    func testSkipsAreNotYes() {
        let summary = WeekSummary(week: WeekKey(.now), answers: answers(1, skipped: 3))
        XCTAssertEqual(summary.yesCount, 1)
        XCTAssertEqual(summary.answeredCount, 1)
        XCTAssertEqual(summary.level, .notice)
    }

    func testSkippingEverythingIsSteadyButFlagged() {
        let summary = WeekSummary(week: WeekKey(.now), answers: Dictionary(uniqueKeysWithValues: WeeklyQuestions.ids.map { ($0, WeeklyResponse.skipped) }))
        XCTAssertEqual(summary.yesCount, 0)
        XCTAssertTrue(summary.skippedEverything)
    }

    func testMissingRowsCountAsSkipped() {
        let week = WeekKey(year: 2026, week: 50)
        let rows = [StoredAnswer(week: week, questionID: "sleep", response: .yes)]
        let summary = WeeklyScoring.summaries(from: rows)[0]
        XCTAssertEqual(summary.answers["planning"], .skipped)
        XCTAssertEqual(summary.yesQuestionIDs, ["sleep"])
    }

    func testSummariesAreNewestFirst() {
        let old = WeekKey(year: 2026, week: 53), new = WeekKey(year: 2027, week: 1)
        let rows = [StoredAnswer(week: old, questionID: "sleep", response: .no),
                    StoredAnswer(week: new, questionID: "sleep", response: .no)]
        XCTAssertEqual(WeeklyScoring.summaries(from: rows).map(\.week), [new, old])
    }

    func testWeekStartIsMondayAndStableWithinAWeek() {
        var calendar = WeeklyScoring.isoCalendar
        calendar.timeZone = TimeZone(identifier: "Europe/Brussels")!
        let wednesday = calendar.date(from: DateComponents(year: 2026, month: 11, day: 25, hour: 15))!
        let sunday = calendar.date(from: DateComponents(year: 2026, month: 11, day: 29, hour: 23))!
        let nextMonday = calendar.date(from: DateComponents(year: 2026, month: 11, day: 30, hour: 1))!
        let week = WeekKey(wednesday, calendar: calendar)
        let start = week.start(calendar: calendar)
        XCTAssertEqual(calendar.component(.weekday, from: start), 2)
        XCTAssertEqual(start, calendar.date(from: DateComponents(year: 2026, month: 11, day: 23)))
        XCTAssertEqual(week, WeekKey(sunday, calendar: calendar))
        XCTAssertNotEqual(week, WeekKey(nextMonday, calendar: calendar))
    }

    // MARK: Week keys

    private func calendar(_ zone: String) -> Calendar {
        var calendar = WeeklyScoring.isoCalendar
        calendar.timeZone = TimeZone(identifier: zone)!
        return calendar
    }

    func testAWeekIsTheSameInEveryTimeZone() {
        let brussels = calendar("Europe/Brussels")
        let wednesday = brussels.date(from: DateComponents(year: 2026, month: 12, day: 16, hour: 12))!
        for zone in ["Europe/Brussels", "Europe/London", "America/New_York", "Asia/Seoul"] {
            let local = calendar(zone)
            let week = WeekKey(wednesday, calendar: local)
            XCTAssertEqual(week, WeekKey(year: 2026, week: 51), zone)
            XCTAssertEqual(local.component(.weekday, from: week.start(calendar: local)), 2, zone)
        }
    }

    func testTheTurnOfTheYearKeepsTheISOYear() {
        let brussels = calendar("Europe/Brussels")
        let newYear = brussels.date(from: DateComponents(year: 2027, month: 1, day: 1, hour: 12))!
        XCTAssertEqual(WeekKey(newYear, calendar: brussels), WeekKey(year: 2026, week: 53))
        XCTAssertLessThan(WeekKey(year: 2026, week: 53), WeekKey(year: 2027, week: 1))
    }

    /// Rows from builds up to 13 hold midnight on Monday in a time zone nobody stored.
    func testOldWeekStartsGiveTheRightWeekFromEveryTimeZone() {
        for zone in TimeZone.knownTimeZoneIdentifiers {
            let local = calendar(zone)
            for (month, day, expected) in [(12, 14, 51), (3, 30, 14), (6, 29, 27)] {
                let midnight = local.startOfDay(for: local.date(
                    from: DateComponents(year: 2026, month: month, day: day, hour: 12))!)
                XCTAssertEqual(WeekKey(legacyWeekStart: midnight), WeekKey(year: 2026, week: expected), zone)
            }
        }
    }

    // MARK: Saving a check-in

    private struct SaveError: Error {}

    func testAFailedSaveKeepsTheAnswersAndCanBeTriedAgain() {
        var draft = CheckinDraft(answers: ["sleep": .yes], tags: [.exams])
        draft.finish(with: [.exams]) { _, _ in throw SaveError() }
        XCTAssertTrue(draft.saveFailed)
        XCTAssertFalse(draft.finished, "a failed save must not lead to the result")
        XCTAssertEqual(draft.answers, ["sleep": .yes])
        XCTAssertEqual(draft.tags, [.exams])

        var saved: [String: WeeklyResponse] = [:]
        draft.finish(with: [.exams]) { answers, _ in saved = answers }
        XCTAssertTrue(draft.finished)
        XCTAssertEqual(saved, ["sleep": .yes])
    }

    func testAFinishedCheckinIsNotSavedTwice() {
        var saves = 0
        var draft = CheckinDraft()
        draft.finish(with: []) { _, _ in saves += 1 }
        draft.finish(with: []) { _, _ in saves += 1 }
        XCTAssertEqual(saves, 1)
    }
}
