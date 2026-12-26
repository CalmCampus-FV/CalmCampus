import SwiftUI

/// First launch: what CalmCampus is, then the optional Apple Health step. The iOS permission
/// sheet only opens when the person taps "Connect Apple Health"; "Not now" skips it.
struct WelcomeView: View {
    @Environment(AppSettings.self) private var settings
    @Environment(HealthModel.self) private var health
    @State private var showHealthStep = false

    private let points: [(S, String)] = [
        (.welcomePoint1, "timer"),
        (.welcomePoint2, "lock"),
        (.welcomePoint3, "trash"),
        (.welcomePoint4, "heart.text.square"),
    ]

    var body: some View {
        NavigationStack {
            // Tighter than other screens so it fits a 6.3 inch iPhone at the default text size; on
            // smaller phones or with larger text it scrolls, and the scroll bar shows that.
            ScreenWithActions(spacing: 12, showsScrollIndicator: true) {
                Image("Wordmark")
                    .resizable().scaledToFit()
                    .frame(maxWidth: 220)
                    .accessibilityLabel("CalmCampus")
                Text(settings.text(.welcomeLead))
                    .font(.system(.headline, design: .serif))
                    .fixedSize(horizontal: false, vertical: true)
                Card {
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(points, id: \.0) { point, symbol in
                            HStack(alignment: .top, spacing: 12) {
                                Image(systemName: symbol)
                                    .font(.callout.weight(.semibold))
                                    .foregroundStyle(Color.ccSage)
                                    .frame(width: 30, height: 30)
                                    .background(Circle().fill(Color.ccSageWash))
                                    .accessibilityHidden(true)
                                Text(settings.text(point))
                                    .font(.callout)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                }
                VStack(spacing: 0) {
                    HStack {
                        Label(settings.text(.languageHeading), systemImage: "globe")
                            .foregroundStyle(Color.ccMuted)
                        Spacer()
                        LanguagePicker().pickerStyle(.menu).labelsHidden()
                    }
                    HStack {
                        Label(settings.text(.countryHeading), systemImage: "flag")
                            .foregroundStyle(Color.ccMuted)
                        Spacer()
                        CountryPicker().pickerStyle(.menu).labelsHidden()
                    }
                }
            } actions: {
                Button(settings.text(.welcomeStart)) {
                    // Without Apple Health on this device there is nothing to ask.
                    if health.state == .unavailable || settings.healthConnected {
                        settings.welcomeSeen = true
                    } else {
                        showHealthStep = true
                    }
                }
                .buttonStyle(.ccPrimary)
            }
            .disclaimerFooter()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(isPresented: $showHealthStep) { WelcomeHealthStep() }
        }
    }
}

struct WelcomeHealthStep: View {
    @Environment(AppSettings.self) private var settings
    @Environment(HealthModel.self) private var health
    @State private var connecting = false

    var body: some View {
        ScreenWithActions(spacing: 24) {
            ZStack(alignment: .bottomTrailing) {
                BrandMark(size: 72)
                Image(systemName: "heart.fill")
                    .font(.title2)
                    .foregroundStyle(Color.ccTerracotta)
                    .padding(8)
                    .background(Circle().fill(Color.ccCard))
                    .offset(x: 14, y: 6)
                    .accessibilityHidden(true)
            }
            .padding(.top, 24)
            Text(settings.text(.welcomeHealthTitle)).font(.ccDisplay)
            Text(settings.text(.welcomeHealthBody))
                .fixedSize(horizontal: false, vertical: true)
            Label(settings.text(.healthAccessNote), systemImage: "hand.raised")
                .font(.footnote)
                .foregroundStyle(Color.ccMuted)
                .fixedSize(horizontal: false, vertical: true)
        } actions: {
            Button {
                connecting = true
                settings.healthConnected = true
                Task {
                    await health.connect()
                    settings.welcomeSeen = true
                }
            } label: {
                if connecting { ProgressView().tint(Color.ccOnSage) } else { Text(settings.text(.healthConnect)) }
            }
            .buttonStyle(.ccPrimary)
            .disabled(connecting)
            Button(settings.text(.welcomeHealthNotNow)) { settings.welcomeSeen = true }
                .buttonStyle(.ccQuiet)
                .disabled(connecting)
        }
        .disclaimerFooter()
        .navigationBarTitleDisplayMode(.inline)
    }
}
