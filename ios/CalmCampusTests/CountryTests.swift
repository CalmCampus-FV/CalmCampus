import XCTest
@testable import CalmCampus

/// The country decides the emergency number and the helplines, so anyone anywhere can use the app.
final class CountryTests: XCTestCase {
    private func makeSettings(region: String?) -> AppSettings {
        let name = "calmcampus.tests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        return AppSettings(defaults: defaults, deviceLanguage: { .en }, deviceRegion: { region })
    }

    func testCountryFollowsTheIPhoneRegionUntilChosen() {
        XCTAssertEqual(makeSettings(region: "BE").country?.code, "BE")
        XCTAssertEqual(makeSettings(region: "US").country?.emergency, "911")
        XCTAssertEqual(makeSettings(region: "GB").country?.emergency, "999")
        XCTAssertEqual(makeSettings(region: "AU").country?.emergency, "000")
    }

    func testUnlistedOrMissingRegionShowsAnotherCountry() {
        for region in ["JP", "BR", nil] {
            let settings = makeSettings(region: region)
            XCTAssertNil(settings.country)
            XCTAssertEqual(settings.countrySelection, Countries.otherCode)
        }
    }

    func testChoosingACountryOverridesTheRegionAndPersists() {
        let name = "calmcampus.tests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        defaults.removePersistentDomain(forName: name)
        let settings = AppSettings(defaults: defaults, deviceLanguage: { .en }, deviceRegion: { "BE" })
        settings.countrySelection = "NL"
        XCTAssertEqual(settings.country?.code, "NL")
        XCTAssertEqual(AppSettings(defaults: defaults, deviceLanguage: { .en }, deviceRegion: { "BE" }).country?.code, "NL")
        settings.countrySelection = Countries.otherCode
        XCTAssertNil(settings.country)
        settings.reset()
        XCTAssertEqual(settings.country?.code, "BE")
    }

    func testInstitutionsFollowTheCountry() {
        for code in ["BE", "NL", "LU", "CH", "FR"] {
            XCTAssertTrue(makeSettings(region: code).showsInstitutions, code)
            XCTAssertFalse(SupportData.institutions(in: code, language: .en).isEmpty, code)
        }
        XCTAssertFalse(makeSettings(region: "US").showsInstitutions)
        XCTAssertFalse(makeSettings(region: nil).showsInstitutions)
    }

    func testAnInstitutionFromAnotherCountryIsNotShown() {
        let settings = makeSettings(region: "BE")
        settings.institutionID = "ugent"
        XCTAssertEqual(settings.institution?.id, "ugent")
        settings.countrySelection = "NL"
        XCTAssertNil(settings.institution)
        XCTAssertEqual(settings.institutionID, "ugent", "kept for when the person switches back")
        settings.countrySelection = "BE"
        XCTAssertEqual(settings.institution?.id, "ugent")
    }

    func testFirstHelpLineFollowsTheAppLanguage() {
        let defaults = UserDefaults(suiteName: "first-line-\(UUID().uuidString)")!
        let french = AppSettings(defaults: defaults, deviceLanguage: { .fr }, deviceRegion: { "BE" })
        XCTAssertTrue(french.firstHelpLine?.languages.contains("fr") ?? false)
        let dutch = AppSettings(defaults: defaults, deviceLanguage: { .nl }, deviceRegion: { "BE" })
        XCTAssertTrue(dutch.firstHelpLine?.languages.contains("nl") ?? false)
        XCTAssertEqual(makeSettings(region: "FR").firstHelpLine?.id, "fr-3114")
        XCTAssertEqual(makeSettings(region: "BE").firstHelpLine?.id, "be-chs", "English in Belgium")
        XCTAssertEqual(makeSettings(region: "CH").firstHelpLine?.id, "ch-heart2heart", "English in Switzerland")
    }

    func testEveryCountryHasAnEmergencyNumberAndAtLeastOneLine() {
        XCTAssertGreaterThanOrEqual(Countries.all.count, 16)
        XCTAssertEqual(Set(Countries.all.map(\.code)).count, Countries.all.count, "duplicate country")
        var ids = Set<String>()
        for country in Countries.all {
            XCTAssertEqual(country.code.count, 2)
            XCTAssertEqual(country.code, country.code.uppercased())
            XCTAssertFalse(country.emergency.isEmpty)
            XCTAssertTrue(country.emergency.allSatisfy(\.isNumber), "\(country.code) emergency \(country.emergency)")
            XCTAssertFalse(country.lines.isEmpty, "\(country.code) has no helpline")
            for line in country.lines {
                XCTAssertTrue(ids.insert(line.id).inserted, "duplicate line id \(line.id)")
                XCTAssertTrue(line.id.hasPrefix(country.code.lowercased() + "-"), line.id)
                XCTAssertGreaterThanOrEqual(line.tel.count, 3, line.id)
                XCTAssertTrue(line.tel.allSatisfy { $0.isNumber || $0 == "+" }, line.id)
                XCTAssertNotNil(URL(string: "tel:" + line.tel), line.id)
            }
        }
    }

    /// Checked on 28 and 29 December 2026. Changing one of these lists means checking that line again.
    func testOpeningHoursAndPriceAreTheCheckedOnes() throws {
        let lines = Countries.all.flatMap(\.lines)
        XCTAssertEqual(Set(lines.filter { !$0.always }.map(\.id)),
                       ["ch-heart2heart", "fr-3040", "it-telefono-amico", "lu-sos-detresse"])
        XCTAssertEqual(Set(lines.filter { !$0.free }.map(\.id)),
                       ["be-chs", "ch-143", "it-telefono-amico", "lu-sos-detresse"])
        let italy = try XCTUnwrap(lines.first { $0.id == "it-telefono-amico" })
        XCTAssertEqual(italy.hours?.en, "Every day from 9:00 to midnight")
    }

    func testLuxembourgSaysWhenEnglishIsSpoken() throws {
        let line = try XCTUnwrap(Countries.country(code: "LU")?.lines.first)
        XCTAssertEqual(line.languages, ["lb", "de", "fr"])
        XCTAssertTrue(try XCTUnwrap(line.languageNote).en.contains("Wednesdays, Saturdays and Sundays"))
    }

    /// The English line is closed most of the day, so its card must say who answers then.
    func testSwitzerlandSaysWhoAnswersWhenTheEnglishLineIsClosed() throws {
        let line = try XCTUnwrap(Countries.country(code: "CH")?.lines.first { $0.id == "ch-heart2heart" })
        XCTAssertEqual(line.hours?.en, "Every day from 18:00 to 23:00")
        let note = try XCTUnwrap(line.languageNote)
        for language in AppLanguage.allCases {
            XCTAssertTrue(note.resolve(language).contains("143"), language.rawValue)
        }
    }

    func testKnownNumbers() {
        func numbers(_ code: String) -> [String] { Countries.country(code: code)?.lines.map(\.number) ?? [] }
        XCTAssertEqual(numbers("BE"), ["1813", "0800 32 123", "106", "107", "02 616 26 26"])
        XCTAssertEqual(numbers("CH"), ["143", "0800 143 000"])
        XCTAssertEqual(numbers("NL"), ["113"])
        XCTAssertEqual(numbers("FR"), ["3114", "3040"])
        XCTAssertEqual(numbers("US"), ["988"])
        XCTAssertEqual(numbers("GB"), ["116 123"])
    }

    func testCountryNamesComeFromIOSInTheAppLanguage() {
        let belgium = Countries.country(code: "be")
        XCTAssertEqual(belgium?.name(.en), "Belgium")
        XCTAssertEqual(belgium?.name(.nl), "België")
        XCTAssertEqual(belgium?.name(.fr), "Belgique")
        let sorted = Countries.sorted(for: .en).map { $0.name(.en) }
        XCTAssertEqual(sorted, sorted.sorted())
    }
}
