import XCTest
@testable import CalmCampus

final class SettingsAndLanguageTests: XCTestCase {
    private func makeDefaults() -> UserDefaults {
        let name = "calmcampus.tests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return defaults
    }

    func testDeviceLanguageIsUsedWhenSupported() {
        XCTAssertEqual(AppLanguage.fromDevice(preferred: ["fr-BE"]), .fr)
        XCTAssertEqual(AppLanguage.fromDevice(preferred: ["nl-BE", "en"]), .nl)
        XCTAssertEqual(AppLanguage.fromDevice(preferred: ["de-DE", "nl"]), .nl)
        XCTAssertEqual(AppLanguage.fromDevice(preferred: ["en-GB"]), .en)
    }

    func testPrivacyPolicyOpensThePageInTheAppLanguage() {
        XCTAssertEqual(AppLanguage.en.privacyPolicyURL.absoluteString, "https://docs.calmcampus.app/privacy/")
        XCTAssertEqual(AppLanguage.nl.privacyPolicyURL.absoluteString, "https://docs.calmcampus.app/nl/privacy/")
        XCTAssertEqual(AppLanguage.fr.privacyPolicyURL.absoluteString, "https://docs.calmcampus.app/fr/privacy/")
    }

    func testUnsupportedDeviceLanguageFallsBackToEnglish() {
        XCTAssertEqual(AppLanguage.fromDevice(preferred: ["de-DE", "ja"]), .en)
        XCTAssertEqual(AppLanguage.fromDevice(preferred: []), .en)
    }

    func testOverrideBeatsDeviceAndPersists() {
        let defaults = makeDefaults()
        let settings = AppSettings(defaults: defaults, deviceLanguage: { .fr })
        XCTAssertEqual(settings.language, .fr)
        settings.languageOverride = .nl
        XCTAssertEqual(AppSettings(defaults: defaults, deviceLanguage: { .fr }).language, .nl)
    }

    func testRemindersAreOffByDefault() {
        XCTAssertFalse(AppSettings(defaults: makeDefaults()).reminderEnabled)
    }

    func testResetClearsChoicesButNotWelcome() {
        let settings = AppSettings(defaults: makeDefaults(), deviceLanguage: { .en })
        settings.welcomeSeen = true
        settings.institutionID = "ugent"
        settings.languageOverride = .nl
        settings.reminderEnabled = true
        settings.countryOverride = "US"
        settings.reset()
        XCTAssertNil(settings.institutionID)
        XCTAssertNil(settings.countryOverride)
        XCTAssertNil(settings.languageOverride)
        XCTAssertFalse(settings.reminderEnabled)
        XCTAssertTrue(settings.welcomeSeen)
    }

    func testHealthIsNotConnectedByDefaultPersistsAndIsClearedByReset() {
        let defaults = makeDefaults()
        let settings = AppSettings(defaults: defaults, deviceLanguage: { .en })
        XCTAssertFalse(settings.healthConnected)
        settings.healthConnected = true
        XCTAssertTrue(AppSettings(defaults: defaults, deviceLanguage: { .en }).healthConnected)
        settings.reset()
        XCTAssertFalse(settings.healthConnected)
        XCTAssertFalse(AppSettings(defaults: defaults, deviceLanguage: { .en }).healthConnected)
    }

    func testReminderIsWeeklyAndLocal() {
        let trigger = ReminderScheduler.trigger()
        XCTAssertTrue(trigger.repeats)
        XCTAssertEqual(trigger.dateComponents.weekday, 1)
    }

    func testCheckinWorksWithoutInstitution() {
        XCTAssertNil(SupportData.institution(id: nil))
        XCTAssertNil(SupportData.institution(id: "other"), "Other is a picker choice, not an institution")
    }

    func testInstitutionsMapToTheirServices() {
        XCTAssertEqual(SupportData.belgium.map(\.id), ["kuleuven", "kulak", "ugent", "uantwerpen", "vub", "uhasselt"])
        XCTAssertEqual(Set(SupportData.institutions.map(\.id)).count, SupportData.institutions.count, "duplicate id")
        for institution in SupportData.institutions {
            XCTAssertNotNil(Countries.country(code: institution.country), "\(institution.id) is in a country without numbers")
            XCTAssertFalse(institution.services.isEmpty, institution.id)
            for service in institution.services {
                for link in service.link?.allValues ?? [] {
                    XCTAssertTrue(link.hasPrefix("https://"), "\(institution.id) link \(link)")
                }
            }
            for service in institution.serviceForLevel.values {
                XCTAssertTrue(institution.services.contains { $0.id == service }, "\(institution.id) maps to missing service \(service)")
            }
        }
    }
}
