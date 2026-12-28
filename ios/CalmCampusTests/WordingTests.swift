import XCTest
@testable import CalmCampus

/// Wording rules for user-facing v1 copy (see CLAUDE.md).
final class WordingTests: XCTestCase {
    /// Every user-facing string in every language, except the disclaimer, which must say it does not diagnose.
    private var strings: [(label: String, text: String)] {
        var result: [(String, String)] = []
        for key in S.allCases where key != .disclaimer {
            for language in AppLanguage.allCases { result.append(("\(key).\(language)", key.text(language))) }
        }
        result += supportTexts
        return result
    }

    private var supportTexts: [(String, String)] {
        var result: [(String, String)] = []
        func add(_ label: String, _ t: LocalizedText?) {
            guard let t else { return }
            for (i, value) in t.allValues.enumerated() { result.append(("\(label)#\(i)", value)) }
        }
        for institution in SupportData.institutions {
            add(institution.id + ".name", institution.name)
            add(institution.id + ".hint", institution.hint)
            add(institution.id + ".advice", institution.advice)
            for service in institution.services {
                add(service.id + ".name", service.name); add(service.id + ".purpose", service.purpose)
                add(service.id + ".note", service.note); add(service.id + ".hours", service.hours)
            }
            for line in institution.campusLines { add(line.id + ".label", line.label); add(line.id + ".detail", line.detail) }
        }
        for country in Countries.all {
            for service in SupportData.nationalServices(in: country.code) {
                add(service.id + ".name", service.name); add(service.id + ".purpose", service.purpose)
            }
            for line in country.lines { add(line.id + ".hours", line.hours); add(line.id + ".languageNote", line.languageNote) }
        }
        return result
    }

    private let banned = [
        "detect", "détect", "diagnosis", "early sign", "early warning", "burnout", "burn-out",
        "premiers signes", "vroege signalen", "opspor", "repérer", "stop burnout", "reach the right support",
        "seconds", "secondes", "seconden", "\u{2014}", "\u{2013}",
        // No act-before-it-gets-worse claims, and support is framed as a choice, not a need.
        "build up", "opstapel", "s'accumulent", "en as besoin",
        // The old "Worth a conversation" closing line (help-seeking lean).
        "sort out what to do first", "bepalen wat je eerst doet", "voir par quoi commencer",
    ]

    func testNoBannedWordsInAnyLanguage() {
        for (label, text) in strings {
            for word in banned {
                XCTAssertFalse(text.lowercased().contains(word), "\(label) contains \"\(word)\": \(text)")
            }
        }
    }

    func testNoEmDashAnywhereIncludingDisclaimer() {
        for language in AppLanguage.allCases {
            XCTAssertFalse(S.disclaimer.text(language).contains("\u{2014}"))
            XCTAssertFalse(S.disclaimer.text(language).contains("\u{2013}"))
        }
    }

    /// An iPhone backup can hold the answers, so no text may promise that nothing leaves the phone.
    func testPrivacyTextIsHonestAboutBackups() {
        for (label, text) in strings {
            for claim in ["nothing leaves this phone", "niets verlaat", "rien ne quitte"] {
                XCTAssertFalse(text.lowercased().contains(claim), "\(label): \(text)")
            }
        }
        XCTAssertTrue(S.privacyBody.text(.en).contains("If you back up your iPhone"))
        XCTAssertTrue(S.privacyBody.text(.nl).contains("reservekopie"))
        XCTAssertTrue(S.privacyBody.text(.fr).contains("sauvegarde"))
    }

    func testNoTimeInSeconds() {
        let pattern = try! NSRegularExpression(pattern: "\\b\\d+\\s*(s|sec|secs|seconds?|secondes?|seconden)\\b", options: .caseInsensitive)
        for (label, text) in strings {
            XCTAssertNil(pattern.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)), "\(label): \(text)")
        }
    }

    func testEveryStringExistsInAllThreeLanguages() {
        for key in S.allCases {
            let entry = S.table[key]
            XCTAssertNotNil(entry, "missing \(key)")
            XCTAssertFalse(entry?.en.isEmpty ?? true); XCTAssertFalse(entry?.nl.isEmpty ?? true)
            XCTAssertFalse(entry?.fr?.isEmpty ?? true, "\(key) has no French")
        }
    }

    func testDisclaimerSaysEverythingRequired() {
        let en = S.disclaimer.text(.en).lowercased()
        XCTAssertTrue(en.contains("students, not medical professionals"))
        XCTAssertTrue(en.contains("does not diagnose or treat"))
        XCTAssertTrue(en.contains("strongly suggest"))
        XCTAssertTrue(en.contains("doctor"))
        XCTAssertTrue(en.contains("student support"))
        for language in AppLanguage.allCases {
            XCTAssertFalse(S.staysOnPhone.text(language).isEmpty)
        }
        XCTAssertTrue(S.staysOnPhone.text(.en).lowercased().contains("stay on this phone"))
    }

    func testCreditKeepsTheUGrave() {
        for language in AppLanguage.allCases {
            let credit = S.aboutCredit.text(language)
            XCTAssertTrue(credit.contains("Braùn"))
            XCTAssertTrue(credit.contains("Hélène David"))
        }
        XCTAssertEqual(S.aboutCredit.text(.en), "Made by Florian Braùn and Hélène David.")
    }

    func testQuestionWordingMatchesTheWebPreview() {
        XCTAssertEqual(S.qSleep.text(.en), "This week, has your sleep been worse than usual?")
        XCTAssertEqual(S.qConnection.text(.nl), "Ging je vrienden, lessen of plannen meer uit de weg dan gewoonlijk?")
        XCTAssertEqual(S.qPlanning.text(.fr), "As-tu eu du mal à organiser ou à planifier tes études ?")
    }

    func testResultNeverShowsAScoreLikeXOfFour() {
        let pattern = try! NSRegularExpression(pattern: "\\b\\d\\s*(of|van|sur|/)\\s*4\\b", options: .caseInsensitive)
        for (label, text) in strings {
            XCTAssertNil(pattern.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)), "\(label): \(text)")
        }
    }

    func testWorthAConversationEndsWithTheApprovedLine() {
        XCTAssertTrue(S.supportBody.text(.en).hasSuffix("talk to someone. Talking it through can be a good first step."))
        XCTAssertTrue(S.supportBody.text(.nl).hasSuffix("met iemand te praten. Erover praten kan een goede eerste stap zijn."))
        XCTAssertTrue(S.supportBody.text(.fr).hasSuffix("parler à quelqu'un. En parler peut être un bon premier pas."))
    }

    func testCheckinIsDescribedAsLessThanAMinute() {
        XCTAssertTrue(S.homeLead.text(.en).contains("less than a minute"))
        XCTAssertTrue(S.welcomePoint1.text(.nl).contains("minder dan een minuut"))
        XCTAssertTrue(S.welcomePoint1.text(.fr).contains("moins d'une minute"))
    }
}
