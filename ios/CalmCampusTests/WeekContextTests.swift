import SwiftData
import XCTest
@testable import CalmCampus

/// The optional marks of what shaped a week, and day length in the chosen country.
final class WeekContextTests: XCTestCase {
    private var calendar: Calendar {
        var c = WeeklyScoring.isoCalendar
        c.timeZone = TimeZone(identifier: "Europe/Brussels")!
        return c
    }

    private func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 12))!
    }

    private func makeContext() throws -> ModelContext {
        let container = try ModelContainer(for: WeeklyAnswer.self, WeeklyTag.self,
                                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        return ModelContext(container)
    }

    // MARK: Marks

    func testNothingSpecialStandsAlone() {
        var selection: Set<WeekTag> = []
        selection = WeekTag.toggling(.exams, in: selection)
        selection = WeekTag.toggling(.ill, in: selection)
        XCTAssertEqual(selection, [.exams, .ill])
        selection = WeekTag.toggling(.nothing, in: selection)
        XCTAssertEqual(selection, [.nothing])
        selection = WeekTag.toggling(.travelled, in: selection)
        XCTAssertEqual(selection, [.travelled])
        selection = WeekTag.toggling(.travelled, in: selection)
        XCTAssertEqual(selection, [])
    }

    func testMarksAreSavedWithTheWeekAndReplacedOnARedo() throws {
        let context = try makeContext()
        let monday = date(2026, 11, 23)
        let friday = date(2026, 11, 27)
        try context.saveWeeklyCheckin(["sleep": .yes], tags: [.exams, .ill], on: monday, calendar: calendar)
        var rows = try context.fetch(FetchDescriptor<WeeklyTag>())
        let week = WeekKey(monday, calendar: calendar)
        XCTAssertEqual(WeeklyTag.tags(rows, week: week), [.exams, .ill])

        try context.saveWeeklyCheckin(["sleep": .no], tags: [], on: friday, calendar: calendar)
        rows = try context.fetch(FetchDescriptor<WeeklyTag>())
        XCTAssertTrue(rows.isEmpty, "a redo without marks removes the old marks of that week")
    }

    func testMarksNeverChangeTheResult() throws {
        let context = try makeContext()
        let day = date(2026, 11, 23)
        try context.saveWeeklyCheckin(["sleep": .yes], tags: [.exams, .ill, .travelled, .social], on: day, calendar: calendar)
        let answers = try context.fetch(FetchDescriptor<WeeklyAnswer>()).map(\.stored)
        XCTAssertEqual(WeeklyScoring.summaries(from: answers)[0].level, .forYesCount(1))
    }

    func testDeleteEverythingRemovesMarks() throws {
        let context = try makeContext()
        try context.saveWeeklyCheckin(["sleep": .yes], tags: [.ill], on: date(2026, 11, 23), calendar: calendar)
        try context.deleteAllWeeklyData()
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<WeeklyTag>()), 0)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<WeeklyAnswer>()), 0)
    }

    func testMarksOverlappingTheHealthWindow() {
        let week1 = WeekKey(date(2026, 11, 30), calendar: calendar) // Monday 30 November
        let week2 = WeekKey(date(2026, 12, 7), calendar: calendar)  // Monday 7 December
        let old = WeekKey(date(2026, 11, 16), calendar: calendar)
        let rows = [
            WeeklyTag(week: week1, tag: .exams),
            WeeklyTag(week: week2, tag: .ill),
            WeeklyTag(week: week2, tag: .nothing),
            WeeklyTag(week: old, tag: .travelled),
        ]
        // The 7 days from Thursday 3 December touch both weeks, but not the old one.
        let start = calendar.startOfDay(for: date(2026, 12, 3))
        XCTAssertEqual(WeeklyTag.tags(rows, overlapping: start, calendar: calendar), [.exams, .ill])
        // Only "nothing special": nothing to show next to the numbers.
        let quiet = [WeeklyTag(week: week2, tag: .nothing)]
        XCTAssertEqual(WeeklyTag.tags(quiet, overlapping: start, calendar: calendar), [])
        // The window that ends on Monday 7 December is the week the check-in of that Monday asks about.
        let before = calendar.startOfDay(for: date(2026, 11, 30))
        XCTAssertEqual(WeeklyTag.tags(rows, overlapping: before, calendar: calendar), [.exams, .ill])
    }

    func testAListOfMarksReadsAsOnePhrase() {
        XCTAssertEqual(WeekTag.list([.travelled, .social], language: .fr), "En voyage, un grand événement social")
        XCTAssertEqual(WeekTag.list([.exams, .ill], language: .en), "Exams or deadlines, feeling ill")
        XCTAssertEqual(WeekTag.list([.ill], language: .nl), "Ziek")
    }

    // MARK: Day length

    func testDayLengthInBrussels() {
        let brussels = DayLength.capitalLatitude["BE"]!
        // Published sunrise to sunset: about 7 h 56 min on 21 December (08:44 to 16:40), 16 h 30 min on 21 June.
        XCTAssertEqual(DayLength.hours(latitude: brussels, on: date(2026, 12, 21), calendar: calendar) * 60, 476, accuracy: 4)
        XCTAssertEqual(DayLength.hours(latitude: brussels, on: date(2026, 6, 21), calendar: calendar) * 60, 990, accuracy: 4)
        // About 12 hours and a few minutes at the equinox.
        XCTAssertEqual(DayLength.hours(latitude: brussels, on: date(2026, 3, 20), calendar: calendar), 12.1, accuracy: 0.15)
    }

    func testDayLengthInTheSouthIsTheOtherWayAround() {
        let wellington = DayLength.capitalLatitude["NZ"]!
        let december = DayLength.hours(latitude: wellington, on: date(2026, 12, 21), calendar: calendar)
        let june = DayLength.hours(latitude: wellington, on: date(2026, 6, 21), calendar: calendar)
        XCTAssertGreaterThan(december, june)
    }

    func testPolarDaysStayInRange() {
        XCTAssertEqual(DayLength.hours(latitude: 80, on: date(2026, 6, 21), calendar: calendar), 24)
        XCTAssertEqual(DayLength.hours(latitude: 80, on: date(2026, 12, 21), calendar: calendar), 0)
    }

    func testChangeOverFourWeeks() throws {
        let change = try XCTUnwrap(DayLength.change(country: "BE", on: date(2026, 12, 14), calendar: calendar))
        XCTAssertLessThan(change.change, -20, "days in Belgium got shorter from mid November to mid December")
        XCTAssertNil(DayLength.change(country: "US", on: date(2026, 12, 14), calendar: calendar))
        XCTAssertNil(DayLength.change(country: nil, on: date(2026, 12, 14), calendar: calendar))
    }

    func testEveryCapitalIsAListedCountry() {
        let listed = Set(Countries.all.map(\.code))
        XCTAssertTrue(Set(DayLength.capitalLatitude.keys).isSubset(of: listed))
    }

    func testDayLengthSentences() {
        let en = String(format: S.dayLengthShorter.text(.en), locale: AppLanguage.en.locale, "Belgium", "7 h 55 min", "40 min")
        XCTAssertEqual(en, "Day length in Belgium: about 7 h 55 min now, 40 min shorter than four weeks ago.")
        let fr = String(format: S.dayLengthLonger.text(.fr), locale: AppLanguage.fr.locale, "Belgique", "9 h 00 min", "15 min")
        XCTAssertEqual(fr, "Durée du jour (Belgique) : environ 9 h 00 min en ce moment, 15 min de plus qu'il y a quatre semaines.")
    }
}
