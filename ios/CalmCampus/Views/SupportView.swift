import SwiftUI

struct SupportView: View {
    @Environment(AppSettings.self) private var settings

    private func institutionName(_ language: AppLanguage) -> String {
        if let institution = settings.institution { return institution.name.resolve(language) }
        return settings.institutionID == SupportView.otherInstitution ? settings.text(.institutionOther) : settings.text(.institutionNone)
    }

    static let otherInstitution = "other"

    /// The picker's value: an institution in the chosen country, "other", or nothing. A choice
    /// made for another country reads as nothing here.
    private var institutionSelection: Binding<String?> {
        Binding(
            get: {
                if let institution = settings.institution { return institution.id }
                return settings.institutionID == SupportView.otherInstitution ? SupportView.otherInstitution : nil
            },
            set: { settings.institutionID = $0 })
    }

    var body: some View {
        let language = settings.language
        let country = settings.country
        NavigationStack {
            Screen(spacing: 24) {
                Text(settings.text(.supportLead))
                    .font(.title3)
                    .foregroundStyle(Color.ccMuted)
                    .fixedSize(horizontal: false, vertical: true)

                EmergencyCard(country: country)

                Section {
                    Card {
                        ChoiceMenu(title: settings.text(.countryHeading),
                                   value: country?.name(language) ?? settings.text(.countryOther)) {
                            CountryPicker()
                        }
                        Text(settings.text(.countryHelp))
                            .font(.footnote)
                            .foregroundStyle(Color.ccMuted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                } header: {
                    SectionTitle(text: settings.text(.countryHeading))
                }

                Section {
                    if let country {
                        ForEach(country.lines) { HelpLineCard(line: $0) }
                    } else {
                        OtherCountryCard()
                    }
                } header: {
                    SectionTitle(text: settings.text(.helplinesHeading))
                }

                if settings.showsInstitutions {
                    Section {
                        Card {
                            ChoiceMenu(title: settings.text(.institutionHeading), value: institutionName(language)) {
                                Picker(settings.text(.institutionHeading), selection: institutionSelection) {
                                    Text(settings.text(.institutionNone)).tag(String?.none)
                                    ForEach(SupportData.institutions(in: country?.code, language: language)) { item in
                                        Text(item.name.resolve(language)).tag(String?.some(item.id))
                                    }
                                    Text(settings.text(.institutionOther)).tag(String?.some(SupportView.otherInstitution))
                                }
                            }
                            Text(settings.text(.institutionHelp))
                                .font(.footnote)
                                .foregroundStyle(Color.ccMuted)
                                .fixedSize(horizontal: false, vertical: true)
                            if settings.institution == nil, settings.institutionID == SupportView.otherInstitution {
                                Text(settings.text(.institutionOtherAdvice)).fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        if let institution = settings.institution {
                            ForEach(institution.services) { ServiceCard(service: $0) }
                            ForEach(institution.campusLines) { LineCard(line: $0) }
                        }
                        ForEach(SupportData.nationalServices(in: country?.code)) { ServiceCard(service: $0) }
                    } header: {
                        SectionTitle(text: settings.text(.institutionHeading))
                    }
                }
            }
            .disclaimerFooter()
            .navigationTitle(settings.text(.supportScreenTitle))
        }
    }
}

/// "In danger right now": the country's emergency number, or the advice to call the local one.
struct EmergencyCard: View {
    let country: Country?
    @Environment(AppSettings.self) private var settings

    var body: some View {
        Card(fill: .ccTerracottaWash) {
            Label {
                Text(country.map { settings.text(.emergencyIntro, $0.emergency) } ?? settings.text(.emergencyIntroOther))
                    .font(.headline)
                    .fixedSize(horizontal: false, vertical: true)
            } icon: {
                Image(systemName: "phone.fill").foregroundStyle(Color.ccTerracotta)
            }
            if let country, let url = URL(string: "tel:" + country.emergency) {
                Link(destination: url) {
                    Label("\(settings.text(.call)) \(country.emergency)", systemImage: "phone.fill")
                }
                .buttonStyle(CallButtonStyle())
            }
        }
    }
}

/// For a country the app has no numbers for: a pointer to Find A Helpline.
struct OtherCountryCard: View {
    @Environment(AppSettings.self) private var settings

    var body: some View {
        Card {
            Text(settings.text(.countryOtherBody)).fixedSize(horizontal: false, vertical: true)
            if let url = URL(string: Countries.findAHelpline) {
                Link(destination: url) { Label(settings.text(.findHelpline), systemImage: "safari") }
                    .buttonStyle(ActionButtonStyle())
            }
        }
    }
}

/// A picker that looks like a field: the current choice, with a chevron, opening a menu.
private struct ChoiceMenu<Choices: View>: View {
    let title: String
    let value: String
    @ViewBuilder var choices: Choices

    var body: some View {
        Menu { choices } label: {
            HStack {
                Text(value)
                    .font(.headline)
                    .foregroundStyle(Color.ccInk)
                    .multilineTextAlignment(.leading)
                Spacer()
                Image(systemName: "chevron.up.chevron.down")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Color.ccSage)
            }
            .padding(.horizontal, 14)
            .frame(minHeight: 48)
            .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.ccSageWash))
        }
        .accessibilityLabel(title)
        .accessibilityValue(value)
    }
}

/// One national helpline: name, what it is for, when it is open, and a call button.
struct HelpLineCard: View {
    let line: HelpLine
    @Environment(AppSettings.self) private var settings

    private var facts: String {
        let language = settings.language
        var parts: [String] = []
        if line.always { parts.append(settings.text(.lineAlways)) }
        if let hours = line.hours { parts.append(hours.resolve(language)) }
        if line.free { parts.append(settings.text(.lineFree)) }
        if line.text { parts.append(settings.text(.lineCallOrText)) }
        if !line.languages.isEmpty {
            let names = line.languages.compactMap { language.locale.localizedString(forLanguageCode: $0) }
            let formatter = ListFormatter()
            formatter.locale = language.locale
            let list = formatter.string(from: names) ?? names.joined(separator: ", ")
            parts.append(settings.text(.lineLanguage, list))
        }
        return parts.joined(separator: "  \u{00B7}  ")
    }

    var body: some View {
        Card {
            Text(line.name).font(.headline)
            Text(settings.text(line.kind == .crisis ? .lineCrisis : .lineListening))
                .fixedSize(horizontal: false, vertical: true)
            Text(facts).font(.subheadline).foregroundStyle(Color.ccMuted)
                .fixedSize(horizontal: false, vertical: true)
            if let note = line.languageNote {
                Text(note.resolve(settings.language)).font(.subheadline).foregroundStyle(Color.ccMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let url = URL(string: "tel:" + line.tel) {
                Link(destination: url) { Label("\(settings.text(.call)) \(line.number)", systemImage: "phone") }
                    .buttonStyle(ActionButtonStyle())
                    .padding(.top, 4)
            }
        }
    }
}

private struct SectionTitle: View {
    let text: String
    var body: some View {
        Text(text).font(.ccTitle3).accessibilityAddTraits(.isHeader).padding(.bottom, -8)
    }
}

struct ServiceCard: View {
    let service: SupportService
    @Environment(AppSettings.self) private var settings

    var body: some View {
        let language = settings.language
        Card {
            Text(service.name.resolve(language)).font(.headline)
            Text(service.purpose.resolve(language)).fixedSize(horizontal: false, vertical: true)
            if let note = service.note {
                Text(note.resolve(language)).font(.footnote).foregroundStyle(Color.ccMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let hours = service.hours {
                Label(hours.resolve(language), systemImage: "clock").font(.footnote).foregroundStyle(Color.ccMuted)
            }
            VStack(spacing: 8) {
                if let phone = service.phone, let url = URL(string: "tel:" + phone.filter { !$0.isWhitespace }) {
                    Link(destination: url) { Label("\(settings.text(.call)) \(phone)", systemImage: "phone") }
                }
                if let link = service.link, let url = URL(string: link.resolve(language)) {
                    Link(destination: url) { Label(settings.text(.website), systemImage: "safari") }
                }
                if let email = service.email, let url = URL(string: "mailto:" + email) {
                    Link(destination: url) { Label(email, systemImage: "envelope") }
                        .accessibilityLabel("\(settings.text(.email)): \(email)")
                }
            }
            .buttonStyle(ActionButtonStyle())
            .padding(.top, 4)
        }
    }
}

private struct LineCard: View {
    let line: EmergencyLine
    @Environment(AppSettings.self) private var settings

    var body: some View {
        let language = settings.language
        Card {
            Text(line.label.resolve(language)).font(.headline)
            Text(line.detail.resolve(language)).font(.subheadline).foregroundStyle(Color.ccMuted)
                .fixedSize(horizontal: false, vertical: true)
            if let url = URL(string: "tel:" + line.tel) {
                Link(destination: url) { Label("\(settings.text(.call)) \(line.number)", systemImage: "phone") }
                    .buttonStyle(ActionButtonStyle())
                    .padding(.top, 4)
            }
        }
    }
}

/// A compact full width row button for calling, opening a site or writing an email.
struct ActionButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Color.ccSage)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .padding(.horizontal, 14)
            .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.ccSageWash))
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

struct CallButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(Color.ccCard)
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(Capsule().fill(Color.ccTerracotta))
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}
