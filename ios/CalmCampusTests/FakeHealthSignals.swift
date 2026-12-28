import Foundation
@testable import CalmCampus

/// A configurable stand in for Apple Health. Never touches HealthKit. Unchecked: every test awaits
/// each call before it looks at the fake again, so nothing runs at the same time.
final class FakeHealthSignals: HealthSignalProvider, @unchecked Sendable {
    var isAvailable: Bool
    var needsRequest: Bool
    var daysToReturn: [HealthDay]
    private(set) var requestAccessCalls = 0
    private(set) var summaryCalls = 0
    private(set) var needsRequestCalls = 0

    init(isAvailable: Bool = true, needsRequest: Bool = true, daysToReturn: [HealthDay] = []) {
        self.isAvailable = isAvailable
        self.needsRequest = needsRequest
        self.daysToReturn = daysToReturn
    }

    func needsAuthorizationRequest() async -> Bool { needsRequestCalls += 1; return needsRequest }
    func requestAccess() async { requestAccessCalls += 1; needsRequest = false }
    func dailySummaries(days: Int) async -> [HealthDay] { summaryCalls += 1; return daysToReturn }
}

/// Fixed calendar and dates for the Health tests.
enum HealthFixtures {
    static let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Brussels")!
        return calendar
    }()
    /// Wednesday 10 December 2025, 14:00.
    static let now = calendar.date(from: DateComponents(year: 2025, month: 12, day: 10, hour: 14))!
    static var today: Date { calendar.startOfDay(for: now) }

    static func day(_ offset: Int) -> Date { calendar.date(byAdding: .day, value: offset, to: today)! }

    /// 28 days ending yesterday: days 1...7 back are "this week", 8...28 back are "usual".
    static func days(week sleep: Double?, _ steps: Int?, usual usualSleep: Double?, _ usualSteps: Int?) -> [HealthDay] {
        (1...28).map { back in
            back <= 7
                ? HealthDay(day: day(-back), steps: steps, asleepHours: sleep)
                : HealthDay(day: day(-back), steps: usualSteps, asleepHours: usualSleep)
        }
    }
}
