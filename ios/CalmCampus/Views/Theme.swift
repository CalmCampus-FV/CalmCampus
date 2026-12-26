import SwiftUI
import UIKit

/// The CalmCampus look, from the logo set in design/brand/logo: warm paper, ink, sage and
/// terracotta, with a serif for headings. Every colour has a light and a dark value.
extension Color {
    private static func adaptive(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? UIColor(hex: dark) : UIColor(hex: light) })
    }

    /// Screen background: warm paper.
    static let ccPaper = adaptive(0xF6EEE1, 0x1A1918)
    /// Cards and grouped rows, a step lighter than the paper.
    static let ccCard = adaptive(0xFFFBF4, 0x272523)
    /// Main text.
    static let ccInk = adaptive(0x201E1D, 0xF5EAD8)
    /// Secondary text.
    static let ccMuted = adaptive(0x6B635A, 0xB3A999)
    /// Hairlines and quiet fills.
    static let ccLine = adaptive(0xE6DACA, 0x3A3734)
    /// The leaf green: buttons, selection, tint.
    static let ccSage = adaptive(0x6E7E53, 0x8FA073)
    /// Text on sage.
    static let ccOnSage = adaptive(0xFFFBF4, 0x1A1918)
    /// The second leaf: warmth and the support pointers. Never used as a warning colour.
    static let ccTerracotta = adaptive(0xB8652F, 0xD98A57)
    /// A soft wash behind sage or terracotta content.
    static let ccSageWash = adaptive(0xE7EADB, 0x2C3226)
    static let ccTerracottaWash = adaptive(0xF6E2D3, 0x3A2A20)
}

extension UIColor {
    convenience init(hex: UInt32) {
        self.init(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                  blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
    }
}

extension Font {
    /// Serif headings, after the wordmark. Sizes follow Dynamic Type.
    static let ccDisplay = Font.system(.largeTitle, design: .serif).weight(.bold)
    static let ccTitle = Font.system(.title, design: .serif).weight(.bold)
    static let ccTitle2 = Font.system(.title2, design: .serif).weight(.semibold)
    static let ccTitle3 = Font.system(.title3, design: .serif).weight(.semibold)
    /// Small uppercase label above a heading.
    static let ccKicker = Font.footnote.weight(.semibold)
}

enum Theme {
    static let corner: CGFloat = 22
    static let padding: CGFloat = 20

    /// Navigation and tab bars in the brand colours, with serif titles. Called once at launch.
    @MainActor static func applyBarAppearance() {
        let ink = UIColor(Color.ccInk)
        func serif(_ style: UIFont.TextStyle, _ weight: UIFont.Weight) -> UIFont {
            let base = UIFont.preferredFont(forTextStyle: style)
            let descriptor = base.fontDescriptor.withDesign(.serif)?
                .addingAttributes([.traits: [UIFontDescriptor.TraitKey.weight: weight]]) ?? base.fontDescriptor
            return UIFontMetrics(forTextStyle: style).scaledFont(for: UIFont(descriptor: descriptor, size: base.pointSize))
        }
        let nav = UINavigationBarAppearance()
        nav.configureWithOpaqueBackground()
        nav.backgroundColor = UIColor(Color.ccPaper)
        nav.shadowColor = .clear
        nav.largeTitleTextAttributes = [.foregroundColor: ink, .font: serif(.largeTitle, .bold)]
        nav.titleTextAttributes = [.foregroundColor: ink, .font: serif(.headline, .semibold)]
        UINavigationBar.appearance().standardAppearance = nav
        // No scrollEdgeAppearance: with this opaque appearance there, iOS 27 leaves the space for
        // a large title but does not draw it (My weeks, Support, About). At the top edge the bar is
        // clear over the same paper colour and keeps the serif title from standardAppearance.
        UINavigationBar.appearance().compactAppearance = nav

        let tab = UITabBarAppearance()
        tab.configureWithOpaqueBackground()
        tab.backgroundColor = UIColor(Color.ccPaper)
        tab.shadowColor = UIColor(Color.ccLine)
        UITabBar.appearance().standardAppearance = tab
        UITabBar.appearance().scrollEdgeAppearance = tab
    }
}

// MARK: Containers

/// A rounded card on the paper background.
struct Card<Content: View>: View {
    var fill: Color = .ccCard
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) { content }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(Theme.padding)
            .background(RoundedRectangle(cornerRadius: Theme.corner, style: .continuous).fill(fill))
            .overlay(RoundedRectangle(cornerRadius: Theme.corner, style: .continuous)
                .strokeBorder(Color.ccLine.opacity(fill == .ccCard ? 1 : 0), lineWidth: 1))
    }
}

/// A scrolling screen on paper, content in a readable column.
struct Screen<Content: View>: View {
    var spacing: CGFloat = 20
    /// Shows the scroll bar, flashed once on appear, so a screen taller than a small phone
    /// shows that it scrolls.
    var showsScrollIndicator = false
    @ViewBuilder var content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: spacing) { content }
                .frame(maxWidth: 560, alignment: .leading)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, Theme.padding)
                .padding(.vertical, 12)
        }
        .scrollIndicators(showsScrollIndicator ? .automatic : .hidden)
        .scrollIndicatorsFlash(onAppear: showsScrollIndicator)
        #if DEBUG
        .defaultScrollAnchor(DebugScreens.scrollAnchor)
        #endif
        .background(Color.ccPaper.ignoresSafeArea())
        .foregroundStyle(Color.ccInk)
    }
}

/// A screen with its main actions pinned under the scrolling content.
struct ScreenWithActions<Content: View, Actions: View>: View {
    var spacing: CGFloat = 20
    var showsScrollIndicator = false
    @ViewBuilder var content: Content
    @ViewBuilder var actions: Actions

    var body: some View {
        VStack(spacing: 0) {
            Screen(spacing: spacing, showsScrollIndicator: showsScrollIndicator) { content }
            VStack(spacing: 4) { actions }
                .frame(maxWidth: 560)
                .padding(.horizontal, Theme.padding)
                .padding(.top, 12)
                .padding(.bottom, 8)
                .frame(maxWidth: .infinity)
                .background(Color.ccPaper)
        }
        .background(Color.ccPaper.ignoresSafeArea())
    }
}

/// Small uppercase label.
struct Kicker: View {
    let text: String
    var color: Color = .ccMuted

    var body: some View {
        Text(text.uppercased(with: .current)).font(.ccKicker).tracking(0.8).foregroundStyle(color)
    }
}

/// The sprout from the logo.
struct BrandMark: View {
    var size: CGFloat = 44

    var body: some View {
        Image("BrandMark").resizable().scaledToFit().frame(width: size, height: size).accessibilityHidden(true)
    }
}

// MARK: Buttons

/// Full width sage button for the one main action on a screen.
struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: 54)
            .padding(.horizontal, 16)
            .foregroundStyle(Color.ccOnSage)
            .background(Capsule().fill(Color.ccSage.opacity(isEnabled ? 1 : 0.4)))
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

/// Full width outlined button for a second action.
struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: 54)
            .padding(.horizontal, 16)
            .foregroundStyle(Color.ccInk)
            .background(Capsule().fill(Color.ccCard))
            .overlay(Capsule().strokeBorder(Color.ccLine, lineWidth: 1.5))
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

/// A text button for quiet actions such as skip or not now.
struct QuietButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.medium))
            .foregroundStyle(Color.ccMuted)
            .frame(maxWidth: .infinity, minHeight: 44)
            .opacity(configuration.isPressed ? 0.5 : 1)
    }
}

extension ButtonStyle where Self == PrimaryButtonStyle { static var ccPrimary: PrimaryButtonStyle { .init() } }
extension ButtonStyle where Self == SecondaryButtonStyle { static var ccSecondary: SecondaryButtonStyle { .init() } }
extension ButtonStyle where Self == QuietButtonStyle { static var ccQuiet: QuietButtonStyle { .init() } }

// MARK: Lists and forms

extension View {
    /// Forms on paper, with card coloured rows, sage controls and ink text.
    func ccForm() -> some View {
        scrollContentBackground(.hidden)
            .background(Color.ccPaper.ignoresSafeArea())
            .foregroundStyle(Color.ccInk)
            .tint(Color.ccSage)
            .environment(\.defaultMinListRowHeight, 48)
            #if DEBUG
            .defaultScrollAnchor(DebugScreens.scrollAnchor)
            #endif
    }
}
