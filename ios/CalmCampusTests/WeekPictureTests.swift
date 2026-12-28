import XCTest
@testable import CalmCampus

final class WeekPictureTests: XCTestCase {
    private let calendar = HealthFixtures.calendar
    private let now = HealthFixtures.now
    private func make(_ days: [HealthDay]) -> WeekPicture { WeekPicture.make(days: days, now: now, calendar: calendar) }
    private func day(_ offset: Int) -> Date { HealthFixtures.day(offset) }

    func testNormalWeekIsAboutUsual() {
        let picture = make(HealthFixtures.days(week: 7, 8000, usual: 7, 8000))
        XCTAssertEqual(picture.sleep, .init(thisWeek: 7, usual: 7, relation: .about))
        XCTAssertEqual(picture.steps, .init(thisWeek: 8000, usual: 8000, relation: .about))
    }

    func testLowerWeek() {
        let picture = make(HealthFixtures.days(week: 5, 3000, usual: 7.5, 8000))
        XCTAssertEqual(picture.sleep?.relation, .lower)
        XCTAssertEqual(picture.steps?.relation, .lower)
        XCTAssertEqual(picture.steps?.thisWeek, 3000)
        XCTAssertEqual(picture.steps?.usual, 8000)
    }

    func testHigherWeek() {
        let picture = make(HealthFixtures.days(week: 9, 12000, usual: 7, 8000))
        XCTAssertEqual(picture.sleep?.relation, .higher)
        XCTAssertEqual(picture.steps?.relation, .higher)
    }

    /// Sleep moves by 30 minutes a night, whatever the usual: one hour less every night is lower.
    func testSleepComparesByThirtyMinutes() {
        XCTAssertEqual(HealthMetric.sleep.comparison, .difference(tolerance: 0.5))
        XCTAssertEqual(make(HealthFixtures.days(week: 6.5, nil, usual: 7.5, nil)).sleep?.relation, .lower)
        XCTAssertEqual(make(HealthFixtures.days(week: 7.0, nil, usual: 7.5, nil)).sleep?.relation, .about)
        XCTAssertEqual(make(HealthFixtures.days(week: 8.0, nil, usual: 7.5, nil)).sleep?.relation, .about)
        XCTAssertEqual(make(HealthFixtures.days(week: 6.9, nil, usual: 7.5, nil)).sleep?.relation, .lower)
        XCTAssertEqual(make(HealthFixtures.days(week: 8.1, nil, usual: 7.5, nil)).sleep?.relation, .higher)
    }

    func testBoundariesReadAsAbout() {
        XCTAssertEqual(make(HealthFixtures.days(week: nil, 8500, usual: nil, 10000)).steps?.relation, .about)
        XCTAssertEqual(make(HealthFixtures.days(week: nil, 11500, usual: nil, 10000)).steps?.relation, .about)
        XCTAssertEqual(make(HealthFixtures.days(week: nil, 8499, usual: nil, 10000)).steps?.relation, .lower)
        XCTAssertEqual(make(HealthFixtures.days(week: nil, 11501, usual: nil, 10000)).steps?.relation, .higher)
        XCTAssertEqual(WeekPicture.relation(0.85, 1), .about)
        XCTAssertEqual(WeekPicture.relation(1.15, 1), .about)
        XCTAssertEqual(WeekPicture.tolerance, 0.15)
    }

    func testUsualOfZeroGivesNoRelation() {
        XCTAssertNil(WeekPicture.relation(5, 0))
        let picture = make(HealthFixtures.days(week: nil, 4000, usual: nil, 0))
        XCTAssertEqual(picture.steps?.usual, 0)
        XCTAssertNil(picture.steps?.relation)
    }

    func testEmptyInputGivesNothing() {
        let picture = make([])
        XCTAssertTrue(picture.metrics.isEmpty)
        XCTAssertTrue(picture.daily.isEmpty)
    }

    func testFewerThanFourDaysInTheWeekHidesThatMetric() {
        var days = HealthFixtures.days(week: 7, 8000, usual: 7, 8000)
        for back in 1...4 { days[back - 1].asleepHours = nil } // 3 sleep days left this week
        let picture = make(days)
        XCTAssertNil(picture.sleep)
        XCTAssertNotNil(picture.steps)
    }

    func testOnlySleepPresentGivesOnlySleep() {
        let picture = make(HealthFixtures.days(week: 7, nil, usual: 7, nil))
        XCTAssertNotNil(picture.sleep)
        XCTAssertNil(picture.steps)
    }

    func testFewerThanSevenUsualDaysGivesNoComparison() {
        XCTAssertEqual(WeekPicture.minimumUsualDays, 7)
        let week = (1...7).map { HealthDay(day: day(-$0), steps: 8000, asleepHours: 7) }
        let usual = (8...13).map { HealthDay(day: day(-$0), steps: 8000, asleepHours: 7) } // 6 days
        let picture = make(week + usual)
        XCTAssertEqual(picture.sleep, .init(thisWeek: 7, usual: nil, relation: nil))
        XCTAssertEqual(picture.steps, .init(thisWeek: 8000, usual: nil, relation: nil))
    }

    func testMissingDaysAreNeverZero() {
        // Four real days at 8000 and three missing days: the week is 8000, not dragged down.
        var days = HealthFixtures.days(week: nil, 8000, usual: nil, 8000)
        for back in 1...3 { days[back - 1].steps = nil }
        for back in 8...20 { days[back - 1].steps = nil } // 8 usual days left
        let picture = make(days)
        XCTAssertEqual(picture.steps, .init(thisWeek: 8000, usual: 8000, relation: .about))
        // Absent days (no entry at all) behave the same.
        let sparse = [1, 3, 5, 7].map { HealthDay(day: day(-$0), steps: 8000, asleepHours: nil) }
            + (8...15).map { HealthDay(day: day(-$0), steps: 8000, asleepHours: nil) }
        XCTAssertEqual(make(sparse).steps?.thisWeek, 8000)
    }

    func testWeekIsTheDailyAverageLikeAppleHealth() {
        var days = HealthFixtures.days(week: nil, 8000, usual: nil, 8000)
        days[0].steps = 15000 // yesterday
        days[1].steps = 1000
        let picture = make(days)
        XCTAssertEqual(picture.steps?.thisWeek, 8000)
        days[0].steps = 22000
        XCTAssertEqual(try XCTUnwrap(make(days).steps?.thisWeek), 9000, accuracy: 0.001)
        XCTAssertEqual(make(days).steps?.relation, .about)
    }

    func testDailyValuesAreKeptOldestFirstWithGaps() throws {
        var days = HealthFixtures.days(week: nil, 8000, usual: nil, 8000)
        days[0].steps = 9100 // yesterday
        days[6].steps = nil  // seven days ago
        let picture = make(days)
        let daily = picture.daily[.steps] ?? []
        XCTAssertEqual(daily.count, 7)
        // The oldest day is there, without a value. Unwrap the list's optional first: `daily.first ?? 0`
        // reads differently in different Xcode versions and failed in CI.
        XCTAssertNil(try XCTUnwrap(daily.first))
        XCTAssertEqual(daily.last ?? nil, 9100)
        XCTAssertEqual(picture.windowStart, day(-7))
        XCTAssertNil(picture.daily[.restingHeartRate], "no bars for a metric that is not shown")
    }

    func testTodaysPartialDayIsIgnored() {
        var days = HealthFixtures.days(week: nil, 8000, usual: nil, 8000)
        days.append(HealthDay(day: HealthFixtures.today, steps: 100, asleepHours: 2))
        let picture = make(days)
        XCTAssertEqual(picture.steps?.thisWeek, 8000)
        XCTAssertNil(picture.sleep)
    }

    func testDaysOlderThanTheUsualAreIgnored() {
        let old = (29...40).map { HealthDay(day: day(-$0), steps: 100, asleepHours: 1) }
        let picture = make(HealthFixtures.days(week: 7, 8000, usual: 7, 8000) + old)
        XCTAssertEqual(picture.steps?.usual, 8000)
        XCTAssertEqual(picture.sleep?.usual, 7)
    }

    func testSeveralSleepSourcesOnOneNightAreNotDoubleCounted() {
        let night = day(-1)
        let totals = SleepSegment.nightlyTotals([
            SleepSegment(day: night, source: "com.whoop", hours: 4),
            SleepSegment(day: night, source: "com.whoop", hours: 3),
            SleepSegment(day: night, source: "com.apple.health", hours: 6.5),
        ])
        XCTAssertEqual(totals[night], 7)
        var days = HealthFixtures.days(week: 7, nil, usual: 7, nil)
        days[0].asleepHours = totals[night]
        XCTAssertEqual(make(days).sleep?.thisWeek, 7)
    }

    /// A watch writes one night as many short periods. The ones before midnight belong to the morning
    /// after: with the watch worn every other night, 8 hours used to read as 4.4.
    func testSleepBeforeMidnightCountsForTheMorningAfter() {
        let periods = [14, 16, 18].flatMap { day in
            [
                SleepRegularity.Period(start: at(2026, 12, day - 1, 22, 30), end: at(2026, 12, day - 1, 23, 50), source: "watch"),
                SleepRegularity.Period(start: at(2026, 12, day - 1, 23, 50), end: at(2026, 12, day, 1, 30), source: "watch"),
                SleepRegularity.Period(start: at(2026, 12, day, 1, 30), end: at(2026, 12, day, 6, 30), source: "watch"),
            ]
        }
        let totals = SleepSegment.nightlyTotals(SleepSegment.nights(periods, calendar: brussels))
        XCTAssertEqual(Set(totals.keys), Set([14, 16, 18].map { night(2026, 12, $0) }), "no extra night the day before")
        for hours in totals.values { XCTAssertEqual(hours, 8, accuracy: 0.001) }
    }

    func testAnAfternoonNapIsNotANight() {
        let nap = SleepRegularity.Period(start: at(2026, 12, 14, 15), end: at(2026, 12, 14, 16), source: "watch")
        XCTAssertTrue(SleepSegment.nights([nap], calendar: brussels).isEmpty)
    }

    func testFormatting() {
        XCTAssertEqual(HealthFormat.sleep(hours: 6 + 40.0 / 60, language: .en), "6 h 40 min")
        XCTAssertEqual(HealthFormat.sleep(hours: 7.02, language: .nl), "7 u 00 min")
        XCTAssertEqual(HealthFormat.sleep(hours: 7 + 47.0 / 60, language: .fr), "7 h 45 min")
        XCTAssertEqual(HealthFormat.steps(7212, language: .en), "7,210")
        XCTAssertEqual(HealthFormat.steps(7212, language: .nl), "7.210")
        XCTAssertTrue(HealthFormat.steps(7212, language: .fr).hasSuffix("210"))
        XCTAssertFalse(HealthFormat.steps(7212, language: .fr).contains(","))
    }

    // MARK: The wider Apple Health set

    /// 28 days ending yesterday with one value for the week and one for the usual.
    private func days(_ metric: HealthMetric, week: Double, usual: Double) -> [HealthDay] {
        (1...28).map { HealthDay(day: day(-$0), values: [metric: $0 <= 7 ? week : usual]) }
    }

    func testEveryMetricIsComparedOnItsOwn() {
        for metric in HealthMetric.allCases where metric.comparison == .ratio {
            let picture = make(days(metric, week: 50, usual: 100))
            XCTAssertEqual(picture.metrics[metric]?.relation, .lower, "\(metric)")
            XCTAssertEqual(picture.metrics.count, 1, "\(metric) leaked into other metrics")
        }
    }

    func testRestingHeartRateOnlyIsReady() {
        let picture = make(days(.restingHeartRate, week: 60, usual: 60))
        XCTAssertNil(picture.sleep)
        XCTAssertEqual(picture.metrics[.restingHeartRate], .init(thisWeek: 60, usual: 60, relation: .about))
        XCTAssertEqual(picture.shown.map(\.metric), [.restingHeartRate])
    }

    func testStateOfMindComparesByDifference() {
        // A ratio would break around zero and for negative valence.
        XCTAssertEqual(make(days(.stateOfMind, week: -0.1, usual: 0.1)).metrics[.stateOfMind]?.relation, .lower)
        XCTAssertEqual(make(days(.stateOfMind, week: 0.05, usual: 0)).metrics[.stateOfMind]?.relation, .about)
        XCTAssertEqual(make(days(.stateOfMind, week: -0.2, usual: -0.6)).metrics[.stateOfMind]?.relation, .higher)
        XCTAssertEqual(WeekPicture.differenceRelation(0.15, 0, tolerance: 0.15), .about)
    }

    func testShownKeepsDisplayOrder() {
        let mixed = (1...28).map {
            HealthDay(day: day(-$0), values: [.heartRateVariability: 40, .stateOfMind: 0.2, .steps: 8000,
                                              .restingHeartRate: 60, .sleepRegularity: 30, .sleep: 7, .daylight: 30])
        }
        XCTAssertEqual(make(mixed).shown.map(\.metric),
                       [.sleep, .sleepRegularity, .steps, .stateOfMind, .restingHeartRate, .daylight, .heartRateVariability])
    }

    func testMoodClasses() {
        XCTAssertEqual(HealthFormat.mood(valence: -1), .healthMood1)
        XCTAssertEqual(HealthFormat.mood(valence: 0), .healthMood4)
        XCTAssertEqual(HealthFormat.mood(valence: 0.2), .healthMood5)
        XCTAssertEqual(HealthFormat.mood(valence: 1), .healthMood7)
        XCTAssertEqual(HealthFormat.mood(valence: 3), .healthMood7)
    }

    func testFormattingOfTheWiderSet() {
        XCTAssertEqual(HealthFormat.value(.exercise, 31.6, language: .en), "32 min")
        XCTAssertEqual(HealthFormat.value(.restingHeartRate, 58.4, language: .en), "58 beats a minute")
        XCTAssertEqual(HealthFormat.value(.heartRateVariability, 41.7, language: .fr), "42 ms")
        XCTAssertEqual(HealthFormat.value(.sleepRegularity, 37, language: .en), "35 min")
        XCTAssertEqual(HealthFormat.value(.sleepRegularity, 72, language: .nl), "1 u 10 min")
        XCTAssertEqual(HealthFormat.value(.sleepRegularity, 1, language: .fr), "0 min")
        XCTAssertEqual(HealthFormat.value(.stateOfMind, 0.5, language: .en), "pleasant")
        for metric in HealthMetric.allCases {
            XCTAssertTrue(S.allCases.contains(HealthFormat.line(metric)))
        }
    }

    // MARK: Sleep regularity

    private var brussels: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Brussels")!
        return calendar
    }

    private func at(_ year: Int, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
        brussels.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))!
    }

    private func night(_ year: Int, _ month: Int, _ day: Int) -> Date {
        brussels.startOfDay(for: at(year, month, day, 12))
    }

    func testMidpointOfANightAcrossMidnight() throws {
        let periods = [SleepRegularity.Period(start: at(2026, 11, 9, 23), end: at(2026, 11, 10, 7), source: "watch")]
        let middles = SleepRegularity.midpoints(periods, calendar: brussels)
        XCTAssertEqual(try XCTUnwrap(middles[night(2026, 11, 10)]), 180, accuracy: 0.001) // 03:00
    }

    func testMidpointBeforeMidnightIsNegative() throws {
        let periods = [SleepRegularity.Period(start: at(2026, 11, 9, 20), end: at(2026, 11, 9, 23), source: "watch")]
        let middles = SleepRegularity.midpoints(periods, calendar: brussels)
        XCTAssertEqual(try XCTUnwrap(middles[night(2026, 11, 10)]), -150, accuracy: 0.001) // 21:30 the evening before
    }

    func testAnAfternoonNapDoesNotMoveTheNight() throws {
        let periods = [
            SleepRegularity.Period(start: at(2026, 11, 9, 23), end: at(2026, 11, 10, 7), source: "watch"),
            SleepRegularity.Period(start: at(2026, 11, 10, 15), end: at(2026, 11, 10, 16), source: "watch"),
        ]
        let middles = SleepRegularity.midpoints(periods, calendar: brussels)
        XCTAssertEqual(middles.count, 1)
        XCTAssertEqual(try XCTUnwrap(middles[night(2026, 11, 10)]), 180, accuracy: 0.001)
    }

    func testAWakeUpInTheNightKeepsTheMiddleWeighted() throws {
        // 23:00 to 03:00 and 04:00 to 06:00: six hours asleep, weighted middle 02:20.
        let periods = [
            SleepRegularity.Period(start: at(2026, 11, 9, 23), end: at(2026, 11, 10, 3), source: "watch"),
            SleepRegularity.Period(start: at(2026, 11, 10, 4), end: at(2026, 11, 10, 6), source: "watch"),
        ]
        let middle = try XCTUnwrap(SleepRegularity.midpoints(periods, calendar: brussels)[night(2026, 11, 10)])
        XCTAssertEqual(middle, 140, accuracy: 0.001)
    }

    func testOnlyTheSourceWithTheMostSleepCounts() throws {
        let periods = [
            SleepRegularity.Period(start: at(2026, 11, 9, 23), end: at(2026, 11, 10, 7), source: "watch"),
            SleepRegularity.Period(start: at(2026, 11, 10, 5), end: at(2026, 11, 10, 6), source: "phone"),
        ]
        let middle = SleepRegularity.midpoints(periods, calendar: brussels)[night(2026, 11, 10)]
        XCTAssertEqual(try XCTUnwrap(middle), 180, accuracy: 0.001)
    }

    func testShiftsBetweenNightsAndGaps() {
        let middles: [Date: Double] = [
            night(2026, 11, 10): 180,
            night(2026, 11, 11): 240,
            night(2026, 11, 12): -30,
            night(2026, 11, 14): 200, // the night before is missing
        ]
        let shifts = SleepRegularity.nightlyShifts(middles, calendar: brussels)
        XCTAssertEqual(shifts[night(2026, 11, 11)], 60)
        XCTAssertEqual(shifts[night(2026, 11, 12)], 270)
        XCTAssertNil(shifts[night(2026, 11, 10)], "no night before: a gap, not zero")
        XCTAssertNil(shifts[night(2026, 11, 14)], "no night before: a gap, not zero")
    }

    func testSummerTimeChangeIsNotAShift() throws {
        // Europe moves the clocks back at 03:00 on 25 October 2026, so the two middles are 25 hours
        // apart. Same clock times on both nights: no shift.
        let periods = [
            SleepRegularity.Period(start: at(2026, 10, 24, 4), end: at(2026, 10, 24, 8), source: "watch"),
            SleepRegularity.Period(start: at(2026, 10, 25, 4), end: at(2026, 10, 25, 8), source: "watch"),
        ]
        let middles = SleepRegularity.midpoints(periods, calendar: brussels)
        let shifts = SleepRegularity.nightlyShifts(middles, calendar: brussels)
        XCTAssertEqual(try XCTUnwrap(shifts[night(2026, 10, 25)]), 0, accuracy: 1)
    }

    func testSleepRegularityComparesByMinutes() {
        XCTAssertEqual(make(days(.sleepRegularity, week: 50, usual: 35)).metrics[.sleepRegularity]?.relation, .about)
        XCTAssertEqual(make(days(.sleepRegularity, week: 70, usual: 35)).metrics[.sleepRegularity]?.relation, .higher)
        XCTAssertEqual(make(days(.sleepRegularity, week: 10, usual: 35)).metrics[.sleepRegularity]?.relation, .lower)
        XCTAssertEqual(HealthFormat.relation(.higher, for: .sleepRegularity), .healthRegularityHigher)
        XCTAssertEqual(HealthFormat.relation(.about, for: .sleepRegularity), .healthAbout)
    }
}
