import XCTest
@testable import CalmCampus

@MainActor
final class HealthModelTests: XCTestCase {
    private var clock = HealthFixtures.now

    private func model(_ fake: FakeHealthSignals) -> HealthModel {
        HealthModel(provider: fake, calendar: HealthFixtures.calendar, now: { [unowned self] in self.clock })
    }

    private func relationOfSteps(_ state: HealthModel.State) -> WeekPicture.Relation? {
        if case .ready(let picture) = state { return picture.steps?.relation }
        return nil
    }

    func testUnavailableNeverAsksOrReads() async {
        let fake = FakeHealthSignals(isAvailable: false)
        let health = model(fake)
        XCTAssertEqual(health.state, .unavailable)
        await health.refresh(connected: true)
        await health.refresh(connected: false)
        XCTAssertEqual(health.state, .unavailable)
        XCTAssertEqual(fake.requestAccessCalls, 0)
        XCTAssertEqual(fake.summaryCalls, 0)
    }

    func testNotConnectedNeverReadsOrAsks() async {
        let fake = FakeHealthSignals(daysToReturn: HealthFixtures.days(week: 7, 8000, usual: 7, 8000))
        let health = model(fake)
        XCTAssertEqual(health.state, .notConnected)
        for _ in 0..<3 { await health.refresh(connected: false) }
        await health.refresh(connected: false, force: true)
        XCTAssertEqual(health.state, .notConnected)
        XCTAssertEqual(fake.summaryCalls, 0)
        XCTAssertEqual(fake.requestAccessCalls, 0)
    }

    func testDeniedLooksLikeNoData() async {
        let fake = FakeHealthSignals(daysToReturn: []) // iOS returns nothing when access is denied
        let health = model(fake)
        await health.connect()
        XCTAssertEqual(health.state, .noData)
        XCTAssertEqual(fake.requestAccessCalls, 1)
    }

    func testEmptyGivesNoData() async {
        let fake = FakeHealthSignals(needsRequest: false, daysToReturn: [])
        let health = model(fake)
        await health.refresh(connected: true)
        XCTAssertEqual(health.state, .noData)
    }

    func testDaysWithoutValuesGiveNoData() async {
        let fake = FakeHealthSignals(daysToReturn: HealthFixtures.days(week: nil, nil, usual: nil, nil))
        let health = model(fake)
        await health.refresh(connected: true)
        XCTAssertEqual(health.state, .noData)
    }

    func testNormalWeekIsReady() async {
        let fake = FakeHealthSignals(daysToReturn: HealthFixtures.days(week: 7, 8000, usual: 7, 8000))
        let health = model(fake)
        await health.refresh(connected: true)
        XCTAssertEqual(relationOfSteps(health.state), .about)
        XCTAssertEqual(fake.summaryCalls, 1)
    }

    func testLowWeekIsReadyAndLower() async {
        let fake = FakeHealthSignals(daysToReturn: HealthFixtures.days(week: 5, 3000, usual: 7.5, 8000))
        let health = model(fake)
        await health.refresh(connected: true)
        XCTAssertEqual(relationOfSteps(health.state), .lower)
        if case .ready(let picture) = health.state { XCTAssertEqual(picture.sleep?.relation, .lower) }
    }

    func testOnlyConnectAsksAndOnlyOnce() async {
        let fake = FakeHealthSignals(daysToReturn: HealthFixtures.days(week: 7, 8000, usual: 7, 8000))
        let health = model(fake)
        await health.refresh(connected: true, force: true)
        await health.refresh(connected: false)
        XCTAssertEqual(fake.requestAccessCalls, 0, "init and refresh must never ask")
        await health.connect()
        XCTAssertEqual(fake.requestAccessCalls, 1)
        // Already answered: iOS has nothing to ask, so connecting again only reads.
        await health.connect()
        XCTAssertEqual(fake.requestAccessCalls, 1)
        XCTAssertEqual(relationOfSteps(health.state), .about)
    }

    func testThrottle() async {
        let fake = FakeHealthSignals(daysToReturn: HealthFixtures.days(week: 7, 8000, usual: 7, 8000))
        let health = model(fake)
        await health.refresh(connected: true)
        clock = clock.addingTimeInterval(30)
        await health.refresh(connected: true)
        XCTAssertEqual(fake.summaryCalls, 1)
        await health.refresh(connected: true, force: true)
        XCTAssertEqual(fake.summaryCalls, 2)
        clock = clock.addingTimeInterval(61)
        await health.refresh(connected: true)
        XCTAssertEqual(fake.summaryCalls, 3)
    }

    /// Access revoked in iOS Settings while the app was in the background: the forced read on
    /// returning to the app must replace the old numbers, even inside the 60 second throttle.
    func testForcedReadAfterRevokedAccessDropsTheOldNumbers() async {
        let fake = FakeHealthSignals(daysToReturn: HealthFixtures.days(week: 7, 8000, usual: 7, 8000))
        let health = model(fake)
        await health.refresh(connected: true)
        XCTAssertEqual(relationOfSteps(health.state), .about)
        fake.daysToReturn = []
        clock = clock.addingTimeInterval(10)
        await health.refresh(connected: true)
        XCTAssertEqual(relationOfSteps(health.state), .about, "an unforced read inside the throttle keeps the numbers")
        await health.refresh(connected: true, force: true)
        XCTAssertEqual(health.state, .noData)
    }

    func testHidingClearsTheNumbers() async {
        let fake = FakeHealthSignals(daysToReturn: HealthFixtures.days(week: 7, 8000, usual: 7, 8000))
        let health = model(fake)
        await health.refresh(connected: true)
        await health.refresh(connected: false)
        XCTAssertEqual(health.state, .notConnected)
        // Reconnecting reads again at once, even within the throttle window.
        await health.refresh(connected: true)
        XCTAssertEqual(fake.summaryCalls, 2)
    }

}
