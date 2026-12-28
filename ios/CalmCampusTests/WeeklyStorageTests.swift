import SwiftData
import XCTest
@testable import CalmCampus

/// The two models as builds up to 13 stored them, without a week number.
enum Build13 {
    @Model final class WeeklyAnswer {
        var weekStart: Date
        var answeredAt: Date
        var questionID: String
        var questionVersion: Int
        var responseRaw: String

        init(weekStart: Date, answeredAt: Date, questionID: String, response: WeeklyResponse) {
            self.weekStart = weekStart
            self.answeredAt = answeredAt
            self.questionID = questionID
            self.questionVersion = 1
            self.responseRaw = response.rawValue
        }
    }

    @Model final class WeeklyTag {
        var weekStart: Date
        var tagID: String

        init(weekStart: Date, tag: WeekTag) {
            self.weekStart = weekStart
            self.tagID = tag.rawValue
        }
    }
}

final class WeeklyStorageTests: XCTestCase {
    private var calendar: Calendar {
        var c = WeeklyScoring.isoCalendar
        c.timeZone = TimeZone(identifier: "Europe/Brussels")!
        return c
    }

    private func makeContext() throws -> ModelContext {
        let container = try ModelContainer(for: WeeklyAnswer.self, WeeklyTag.self,
                                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        return ModelContext(container)
    }

    private func all(_ context: ModelContext) throws -> [WeeklyAnswer] {
        try context.fetch(FetchDescriptor<WeeklyAnswer>())
    }

    func testOneEntryPerWeekEvenWhenRedone() throws {
        let context = try makeContext()
        let monday = calendar.date(from: DateComponents(year: 2026, month: 11, day: 23, hour: 9))!
        let friday = calendar.date(from: DateComponents(year: 2026, month: 11, day: 27, hour: 9))!
        try context.saveWeeklyCheckin(["sleep": .yes, "planning": .yes], on: monday, calendar: calendar)
        try context.saveWeeklyCheckin(["sleep": .no, "planning": .no, "energy": .no, "connection": .no], on: friday, calendar: calendar)

        let rows = try all(context)
        XCTAssertEqual(rows.count, WeeklyQuestions.all.count)
        XCTAssertEqual(Set(rows.map(\.week)).count, 1)
        XCTAssertEqual(WeeklyScoring.summaries(from: rows.map(\.stored))[0].level, .steady)
    }

    func testDifferentWeeksAreKeptSeparately() throws {
        let context = try makeContext()
        let week1 = calendar.date(from: DateComponents(year: 2026, month: 11, day: 17))!
        let week2 = calendar.date(from: DateComponents(year: 2026, month: 11, day: 24))!
        try context.saveWeeklyCheckin(["sleep": .yes], on: week1, calendar: calendar)
        try context.saveWeeklyCheckin(["sleep": .no], on: week2, calendar: calendar)
        XCTAssertEqual(try all(context).count, WeeklyQuestions.all.count * 2)
        XCTAssertEqual(WeeklyScoring.summaries(from: try all(context).map(\.stored)).count, 2)
    }

    func testUnansweredQuestionsAreStoredAsSkipped() throws {
        let context = try makeContext()
        try context.saveWeeklyCheckin(["sleep": .yes], calendar: calendar)
        let rows = try all(context)
        XCTAssertEqual(rows.count, 4)
        XCTAssertEqual(rows.filter { $0.response == .skipped }.count, 3)
        XCTAssertEqual(rows.first { $0.questionID == "connection" }?.questionVersion, 2)
    }

    func testDeleteAllRemovesEverything() throws {
        let context = try makeContext()
        try context.saveWeeklyCheckin(["sleep": .yes], calendar: calendar)
        try context.deleteAllWeeklyData()
        XCTAssertTrue(try all(context).isEmpty)
    }

    // MARK: Time zones and older builds

    private func iso(_ zone: String) -> Calendar {
        var calendar = WeeklyScoring.isoCalendar
        calendar.timeZone = TimeZone(identifier: zone)!
        return calendar
    }

    /// A store file in its own temporary folder, removed after the test.
    private func temporaryStore() throws -> URL {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        addTeardownBlock { try? FileManager.default.removeItem(at: folder) }
        return folder.appendingPathComponent("weeks.store")
    }

    func testARedoAfterATripReplacesTheSameWeek() throws {
        let context = try makeContext()
        let monday = calendar.date(from: DateComponents(year: 2026, month: 12, day: 14, hour: 9))!
        let friday = calendar.date(from: DateComponents(year: 2026, month: 12, day: 18, hour: 9))!
        try context.saveWeeklyCheckin(["sleep": .yes], tags: [.exams], on: monday, calendar: calendar)
        try context.saveWeeklyCheckin(["sleep": .no], tags: [.travelled], on: friday, calendar: iso("Europe/London"))

        XCTAssertEqual(try all(context).count, WeeklyQuestions.all.count)
        let summaries = WeeklyScoring.summaries(from: try all(context).map(\.stored))
        XCTAssertEqual(summaries.count, 1)
        XCTAssertEqual(summaries[0].answers["sleep"], .no)
        XCTAssertEqual(try context.fetch(FetchDescriptor<WeeklyTag>()).map(\.tag), [.travelled])
    }

    /// Opens a store written by build 13 with today's models, as an update from TestFlight does.
    func testAStoreFromBuild13IsMigrated() throws {
        let url = try temporaryStore()
        let brussels = calendar.date(from: DateComponents(year: 2026, month: 12, day: 14))!
        let london = iso("Europe/London").date(from: DateComponents(year: 2026, month: 12, day: 14))!
        let earlier = calendar.date(from: DateComponents(year: 2026, month: 12, day: 7))!
        do {
            let container = try ModelContainer(for: Build13.WeeklyAnswer.self, Build13.WeeklyTag.self,
                                               configurations: ModelConfiguration(url: url))
            let context = ModelContext(container)
            for id in WeeklyQuestions.ids {
                context.insert(Build13.WeeklyAnswer(weekStart: earlier, answeredAt: earlier, questionID: id, response: .no))
                // The same week twice: once in Brussels, then again in London two days later.
                context.insert(Build13.WeeklyAnswer(weekStart: brussels, answeredAt: brussels, questionID: id, response: .yes))
                context.insert(Build13.WeeklyAnswer(weekStart: london, answeredAt: london.addingTimeInterval(2 * 86_400),
                                                    questionID: id, response: .no))
            }
            context.insert(Build13.WeeklyTag(weekStart: earlier, tag: .social))
            context.insert(Build13.WeeklyTag(weekStart: brussels, tag: .exams))
            context.insert(Build13.WeeklyTag(weekStart: london, tag: .travelled))
            try context.save()
        }

        let context = ModelContext(try ModelContainer(for: WeeklyAnswer.self, WeeklyTag.self,
                                                      configurations: ModelConfiguration(url: url)))
        XCTAssertEqual(try all(context).count, WeeklyQuestions.all.count * 3)
        try context.migrateWeekKeys()

        let rows = try all(context)
        XCTAssertEqual(rows.count, WeeklyQuestions.all.count * 2, "the same week twice becomes one")
        XCTAssertTrue(rows.allSatisfy { $0.isoYear == 2026 })
        let summaries = WeeklyScoring.summaries(from: rows.map(\.stored))
        XCTAssertEqual(summaries.map(\.week), [WeekKey(year: 2026, week: 51), WeekKey(year: 2026, week: 50)])
        XCTAssertEqual(summaries[0].answers["sleep"], .no, "the newest check-in stays")
        let tags = try context.fetch(FetchDescriptor<WeeklyTag>())
        XCTAssertEqual(WeeklyTag.tags(tags, week: WeekKey(year: 2026, week: 51)), [.travelled])
        XCTAssertEqual(WeeklyTag.tags(tags, week: WeekKey(year: 2026, week: 50)), [.social])
    }

    /// A store that cannot be written to: the error comes back and the saved week is untouched.
    func testAFailedSaveThrowsAndChangesNothing() throws {
        let url = try temporaryStore()
        let monday = calendar.date(from: DateComponents(year: 2026, month: 12, day: 14, hour: 9))!
        do {
            let context = ModelContext(try ModelContainer(for: WeeklyAnswer.self, WeeklyTag.self,
                                                          configurations: ModelConfiguration(url: url)))
            try context.saveWeeklyCheckin(["sleep": .yes], tags: [.exams], on: monday, calendar: calendar)
        }
        let context = ModelContext(try ModelContainer(for: WeeklyAnswer.self, WeeklyTag.self,
                                                      configurations: ModelConfiguration(url: url, allowsSave: false)))
        XCTAssertThrowsError(try context.saveWeeklyCheckin(["sleep": .no], tags: [.ill], on: monday, calendar: calendar))
        XCTAssertEqual(try all(context).count, WeeklyQuestions.all.count)
        XCTAssertEqual(try context.fetch(FetchDescriptor<WeeklyTag>()).map(\.tag), [.exams])
        XCTAssertEqual(WeeklyScoring.summaries(from: try all(context).map(\.stored)).first?.answers["sleep"], .yes)
    }
}
