import Foundation

enum AppLanguage: String, CaseIterable, Identifiable {
    case en, fr, nl

    var id: String { rawValue }

    /// Shown in its own language, whatever the app language is.
    var nativeName: String {
        switch self {
        case .en: "English"
        case .fr: "Français"
        case .nl: "Nederlands"
        }
    }

    var locale: Locale { Locale(identifier: rawValue) }

    /// The privacy policy page in this language. The app makes no request itself: About
    /// hands the URL to Safari only when it is tapped.
    var privacyPolicyURL: URL {
        switch self {
        case .en: URL(string: "https://docs.calmcampus.app/privacy/")!
        case .fr: URL(string: "https://docs.calmcampus.app/fr/privacy/")!
        case .nl: URL(string: "https://docs.calmcampus.app/nl/privacy/")!
        }
    }

    /// First supported language in the device's preference list, otherwise English.
    static func fromDevice(preferred: [String] = Locale.preferredLanguages) -> AppLanguage {
        for tag in preferred {
            let code = Locale(identifier: tag).language.languageCode?.identifier ?? String(tag.prefix(2))
            if let match = AppLanguage(rawValue: code.lowercased()) { return match }
        }
        return .en
    }
}
