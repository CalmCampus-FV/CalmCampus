import SwiftData
import SwiftUI

struct AboutView: View {
    static let contactEmail = "contact@calmcampus.app"

    @Environment(AppSettings.self) private var settings
    @Environment(HealthModel.self) private var health
    @Environment(\.modelContext) private var modelContext
    @Environment(\.openURL) private var openURL
    @State private var confirmDelete = false
    @State private var deleted = false
    @State private var deleteFailed = false
    @State private var reminderDenied = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(alignment: .leading, spacing: 14) {
                        Image("Wordmark").resizable().scaledToFit().frame(maxWidth: 200)
                            .accessibilityLabel("CalmCampus")
                        Text(settings.text(.aboutIntro)).fixedSize(horizontal: false, vertical: true)
                        Text(settings.text(.aboutCredit)).font(.footnote).foregroundStyle(Color.ccMuted)
                    }
                    .padding(.vertical, 8)
                }
                .listRowBackground(Color.ccCard)

                Section {
                    LanguagePicker().pickerStyle(.menu)
                    CountryPicker().pickerStyle(.menu)
                } header: { Text(settings.text(.languageAndCountryHeading)) }
                .listRowBackground(Color.ccCard)

                Section {
                    Toggle(isOn: reminderBinding) {
                        Label(settings.text(.reminderToggle), systemImage: "bell")
                    }
                    Text(settings.text(.reminderBody)).font(.footnote).foregroundStyle(Color.ccMuted)
                    if reminderDenied {
                        Text(settings.text(.reminderDenied)).font(.footnote)
                    }
                } header: { Text(settings.text(.reminderHeading)) }
                .listRowBackground(Color.ccCard)

                Section {
                    Text(settings.text(.healthIntro)).fixedSize(horizontal: false, vertical: true)
                    Text(settings.text(.healthScreenTime)).foregroundStyle(Color.ccMuted)
                    HealthStatusView(intro: nil, compact: true)
                    if settings.healthConnected {
                        Button(settings.text(.healthHide)) { settings.healthConnected = false }
                        Text(settings.text(.healthAccessNote)).font(.footnote).foregroundStyle(Color.ccMuted)
                    }
                } header: { Text(settings.text(.healthHeading)) }
                .listRowBackground(Color.ccCard)
                .task(id: settings.healthConnected) {
                    await health.refresh(connected: settings.healthConnected)
                }

                Section {
                    Label {
                        Text(settings.text(.privacyBody)).fixedSize(horizontal: false, vertical: true)
                    } icon: {
                        Image(systemName: "lock").foregroundStyle(Color.ccSage)
                    }
                    Link(destination: settings.language.privacyPolicyURL) {
                        Label(settings.text(.privacyPolicyLink), systemImage: "safari")
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                            .contentShape(Rectangle())
                    }
                    .accessibilityHint(settings.text(.privacyPolicyHint))
                } header: { Text(settings.text(.privacyHeading)) }
                .listRowBackground(Color.ccCard)

                Section {
                    Text(settings.text(.feedbackBody)).font(.footnote).foregroundStyle(Color.ccMuted)
                    Button(action: sendFeedback) {
                        Label(settings.text(.feedbackButton), systemImage: "envelope")
                    }
                } header: { Text(settings.text(.feedbackHeading)) }
                .listRowBackground(Color.ccCard)

                Section {
                    Text(settings.text(.deleteBody)).font(.footnote).foregroundStyle(Color.ccMuted)
                    Button(role: .destructive) { confirmDelete = true } label: {
                        Label(settings.text(.deleteButton), systemImage: "trash")
                    }
                    if deleted { Text(settings.text(.deleteDone)).font(.footnote) }
                    if deleteFailed { Text(settings.text(.deleteFailed)).font(.footnote) }
                } header: { Text(settings.text(.deleteHeading)) }
                .listRowBackground(Color.ccCard)

                Section {
                    HStack(spacing: 10) {
                        BrandMark(size: 22)
                        Text(settings.text(.version, appVersion)).font(.footnote).foregroundStyle(Color.ccMuted)
                    }
                }
                .listRowBackground(Color.ccCard)
            }
            .ccForm()
            .disclaimerFooter()
            .navigationTitle(settings.text(.aboutTitle))
            // An alert, centred on screen: a confirmation dialog shows as a small popover
            // pinned to the top of the screen on recent iOS versions.
            .alert(settings.text(.deleteConfirm), isPresented: $confirmDelete) {
                Button(settings.text(.deleteYes), role: .destructive, action: deleteEverything)
                Button(settings.text(.deleteCancel), role: .cancel) {}
            } message: {
                Text(settings.text(.deleteBody))
            }
            .task {
                // The reminder can be turned off in iOS Settings: say so instead of showing it on.
                if settings.reminderEnabled, !(await ReminderScheduler.isAuthorized()) {
                    // Cancel it too: it would fire again, with the switch off, once iOS allows notifications.
                    ReminderScheduler.disable()
                    settings.reminderEnabled = false
                    reminderDenied = true
                }
            }
        }
    }

    private var appVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
    }

    private var reminderBinding: Binding<Bool> {
        Binding(
            get: { settings.reminderEnabled },
            set: { on in
                if on {
                    Task {
                        let ok = await ReminderScheduler.enable(language: settings.language)
                        settings.reminderEnabled = ok
                        reminderDenied = !ok
                    }
                } else {
                    ReminderScheduler.disable()
                    settings.reminderEnabled = false
                    reminderDenied = false
                }
            })
    }

    private func sendFeedback() {
        var components = URLComponents()
        components.scheme = "mailto"
        components.path = Self.contactEmail
        components.queryItems = [
            URLQueryItem(name: "subject", value: settings.text(.feedbackSubject)),
            URLQueryItem(name: "body", value: settings.text(.feedbackTemplate)),
        ]
        if let url = components.url { openURL(url) }
    }

    private func deleteEverything() {
        deleted = false
        deleteFailed = false
        do {
            try modelContext.deleteAllWeeklyData()
        } catch {
            // Discard the unsaved deletions so the context matches the store, keep the
            // settings and reminder as they are, and never claim the data was erased.
            modelContext.rollback()
            deleteFailed = true
            return
        }
        ReminderScheduler.disable()
        settings.reset()
        deleted = true
    }
}
