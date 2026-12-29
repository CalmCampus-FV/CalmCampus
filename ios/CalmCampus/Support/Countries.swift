import Foundation

/// A national helpline. Names are proper nouns and stay as the service writes them; the rest of
/// the description is built from `S` keys so it is translated and checked by the wording tests.
struct HelpLine: Identifiable, Equatable {
    enum Kind: Equatable {
        /// For moments that feel like too much, including thoughts of suicide.
        case crisis
        /// Someone to talk to, about anything.
        case listening
    }

    enum Opening: Equatable {
        /// Open 24 hours a day, every day.
        case always
        case hours(LocalizedText)
    }

    let id: String
    let name: String
    /// As people write it in that country.
    let number: String
    let kind: Kind
    /// Required, with no default: a line whose hours nobody checked must not read as open 24/7.
    let opening: Opening
    /// True only when the service or an official page says the call itself is free. Required, so a
    /// forgotten value cannot turn into a promise. When it is false the card says nothing about price.
    let free: Bool
    /// The number also takes text messages.
    var text = false
    /// Spoken languages, as ISO codes, shown when the country has more than one language.
    var languages: [String] = []
    /// A full sentence about languages: one only offered at certain times, or who answers in another.
    var languageNote: LocalizedText?

    var always: Bool { opening == .always }
    /// Opening hours when the line is not always open.
    var hours: LocalizedText? {
        if case .hours(let text) = opening { return text }
        return nil
    }

    /// Digits (and a leading +) for the tel: link.
    var tel: String { number.filter { $0.isNumber || $0 == "+" } }
}

/// Emergency number and national helplines for one country.
struct Country: Identifiable, Equatable {
    /// ISO 3166 region code, such as "BE".
    let code: String
    let emergency: String
    let lines: [HelpLine]

    var id: String { code }

    /// The country's name in the app language, from iOS.
    func name(_ language: AppLanguage) -> String {
        language.locale.localizedString(forRegionCode: code) ?? code
    }
}

/// Countries with checked numbers. Anyone elsewhere sees the "another country" page, which
/// points to their local emergency number and to Find A Helpline.
///
/// Numbers checked on 16 December 2026, opening hours, price and languages on 28 December 2026,
/// against each service's own site, a government page or, for some hours, a national directory.
/// The English lines in Belgium and Switzerland were checked on 29 December 2026.
/// Re-check every number before each release.
enum Countries {
    /// Stored as the country choice when the person picks a country that is not in the list.
    static let otherCode = "other"
    /// A free directory of checked helplines in many countries, run by ThroughLine.
    static let findAHelpline = "https://findahelpline.com"

    static let all: [Country] = [
        Country(code: "AT", emergency: "112", lines: [
            HelpLine(id: "at-telefonseelsorge", name: "TelefonSeelsorge", number: "142", kind: .listening,
                     opening: .always, free: true),
        ]),
        Country(code: "AU", emergency: "000", lines: [
            HelpLine(id: "au-lifeline", name: "Lifeline", number: "13 11 14", kind: .crisis,
                     opening: .always, free: true), // free from mobiles, a local call from a landline
        ]),
        Country(code: "BE", emergency: "112", lines: [
            HelpLine(id: "be-zelfmoordlijn", name: "Zelfmoordlijn 1813", number: "1813", kind: .crisis,
                     opening: .always, free: true, languages: ["nl"]),
            HelpLine(id: "be-cps", name: "Centre de Prévention du Suicide", number: "0800 32 123", kind: .crisis,
                     opening: .always, free: true, languages: ["fr"]),
            HelpLine(id: "be-tele-onthaal", name: "Tele-Onthaal", number: "106", kind: .listening,
                     opening: .always, free: true, languages: ["nl"]),
            HelpLine(id: "be-tele-accueil", name: "Télé-Accueil", number: "107", kind: .listening,
                     opening: .always, free: true, languages: ["fr"]),
            // The new number. The old one, 02 648 40 14, is still on many sites but stops around mid-2028.
            // Not free: the provider may charge a connection fee (chsbelgium.org/helpline).
            HelpLine(id: "be-chs", name: "Community Help Service (CHS)", number: "02 616 26 26", kind: .crisis,
                     opening: .always, free: false, languages: ["en"]),
        ]),
        Country(code: "CA", emergency: "911", lines: [
            HelpLine(id: "ca-988", name: "9-8-8 Suicide Crisis Helpline", number: "988", kind: .crisis,
                     opening: .always, free: true, text: true, languages: ["en", "fr"]),
        ]),
        Country(code: "CH", emergency: "112", lines: [
            // Not free: up to CHF 0.20 a call (bakom.admin.ch, ch.ch).
            HelpLine(id: "ch-143", name: "Die Dargebotene Hand / La Main Tendue", number: "143", kind: .listening,
                     opening: .always, free: false, languages: ["de", "fr", "it"]),
            // The English line of 143. Its terms call it a temporary project, so check that it still runs.
            HelpLine(id: "ch-heart2heart", name: "Heart2Heart (143)", number: "0800 143 000", kind: .listening,
                     opening: .hours(LocalizedText(en: "Every day from 18:00 to 23:00",
                                                   nl: "Elke dag van 18 tot 23 uur",
                                                   fr: "Tous les jours de 18 h à 23 h")),
                     free: true, languages: ["en"],
                     languageNote: LocalizedText(
                        en: "At other times, 143 answers day and night in German, French and Italian.",
                        nl: "Op andere momenten kun je dag en nacht 143 bellen, in het Duits, Frans en Italiaans.",
                        fr: "En dehors de ces heures, le 143 répond jour et nuit en allemand, français et italien.")),
        ]),
        Country(code: "DE", emergency: "112", lines: [
            HelpLine(id: "de-telefonseelsorge", name: "TelefonSeelsorge", number: "0800 111 0 111", kind: .listening,
                     opening: .always, free: true),
        ]),
        Country(code: "ES", emergency: "112", lines: [
            HelpLine(id: "es-024", name: "Línea 024", number: "024", kind: .crisis,
                     opening: .always, free: true),
        ]),
        Country(code: "FR", emergency: "112", lines: [
            HelpLine(id: "fr-3114", name: "3114", number: "3114", kind: .crisis,
                     opening: .always, free: true),
            // The national line for students, from 1 July 2026 (etudiant.gouv.fr/fr/3040).
            HelpLine(id: "fr-3040", name: "3040, ligne étudiante", number: "3040", kind: .listening,
                     opening: .hours(LocalizedText(
                        en: "Monday to Friday from 10:00 to 21:00, Saturday from 10:00 to 14:00",
                        nl: "Maandag tot vrijdag van 10 tot 21 uur, zaterdag van 10 tot 14 uur",
                        fr: "Du lundi au vendredi de 10 h à 21 h, le samedi de 10 h à 14 h")),
                     free: true),
        ]),
        Country(code: "GB", emergency: "999", lines: [
            HelpLine(id: "gb-samaritans", name: "Samaritans", number: "116 123", kind: .listening,
                     opening: .always, free: true),
        ]),
        Country(code: "IE", emergency: "112", lines: [
            HelpLine(id: "ie-pieta", name: "Pieta", number: "1800 247 247", kind: .crisis,
                     opening: .always, free: true),
            HelpLine(id: "ie-samaritans", name: "Samaritans", number: "116 123", kind: .listening,
                     opening: .always, free: true),
        ]),
        Country(code: "IT", emergency: "112", lines: [
            // From 9:00 to midnight since 1 September 2024 (telefonoamico.it).
            HelpLine(id: "it-telefono-amico", name: "Telefono Amico", number: "02 2327 2327", kind: .listening,
                     opening: .hours(LocalizedText(en: "Every day from 9:00 to midnight",
                                                   nl: "Elke dag van 9 uur tot middernacht",
                                                   fr: "Tous les jours de 9 h à minuit")),
                     free: false),
        ]),
        Country(code: "LU", emergency: "112", lines: [
            // The help is free, but no source says the call itself is, so the card does not claim it.
            HelpLine(id: "lu-sos-detresse", name: "SOS Détresse", number: "45 45 45", kind: .listening,
                     opening: .hours(LocalizedText(
                        en: "Every day from 11:00 to 23:00, on Fridays and Saturdays until 3:00",
                        nl: "Elke dag van 11 tot 23 uur, op vrijdag en zaterdag tot 3 uur",
                        fr: "Tous les jours de 11 h à 23 h, le vendredi et le samedi jusqu'à 3 h")),
                     free: false, languages: ["lb", "de", "fr"],
                     languageNote: LocalizedText(
                        en: "In English only on Wednesdays, Saturdays and Sundays, from 11:00 to 23:00.",
                        nl: "In het Engels alleen op woensdag, zaterdag en zondag, van 11 tot 23 uur.",
                        fr: "En anglais seulement le mercredi, le samedi et le dimanche, de 11 h à 23 h.")),
        ]),
        Country(code: "NL", emergency: "112", lines: [
            HelpLine(id: "nl-113", name: "113 Zelfmoordpreventie", number: "113", kind: .crisis,
                     opening: .always, free: true), // free since October 2025
        ]),
        Country(code: "NZ", emergency: "111", lines: [
            HelpLine(id: "nz-1737", name: "1737, Need to talk?", number: "1737", kind: .listening,
                     opening: .always, free: true, text: true),
        ]),
        Country(code: "PT", emergency: "112", lines: [
            HelpLine(id: "pt-1411", name: "Linha 1411", number: "1411", kind: .crisis,
                     opening: .always, free: true),
        ]),
        Country(code: "US", emergency: "911", lines: [
            HelpLine(id: "us-988", name: "988 Suicide & Crisis Lifeline", number: "988", kind: .crisis,
                     opening: .always, free: true, text: true),
        ]),
    ]

    static func country(code: String?) -> Country? {
        guard let code else { return nil }
        return all.first { $0.code == code.uppercased() }
    }

    /// Countries in alphabetical order for the app language.
    static func sorted(for language: AppLanguage) -> [Country] {
        all.sorted { $0.name(language).compare($1.name(language), locale: language.locale) == .orderedAscending }
    }

    /// The iPhone's region, such as "BE", or nil when iOS has none.
    static func deviceRegion() -> String? { Locale.current.region?.identifier }
}
