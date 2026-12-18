#if !SOLFECRAFT_XCODE_APP
import SolfecraftCore
#endif
import SwiftUI

struct SolfecraftRootView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Bindable var store: SolfecraftStore

    @State private var searchQuery: String = ""

    var body: some View {
        NavigationStack {
            TabView(selection: $store.selectedTab) {
                PathPlaceholderView(store: store)
                    .tabItem { Label(SolfecraftTab.path.title, systemImage: SolfecraftTab.path.systemImage) }
                    .tag(SolfecraftTab.path)

                GuidedLessonPianoView(store: store)
                    .tabItem { Label(SolfecraftTab.lesson.title, systemImage: SolfecraftTab.lesson.systemImage) }
                    .tag(SolfecraftTab.lesson)

                HarmonyEarTrainingView(store: store)
                    .tabItem { Label(SolfecraftTab.harmony.title, systemImage: SolfecraftTab.harmony.systemImage) }
                    .tag(SolfecraftTab.harmony)

                ToolsSettingsView(store: store)
                    .tabItem { Label(SolfecraftTab.tools.title, systemImage: SolfecraftTab.tools.systemImage) }
                    .tag(SolfecraftTab.tools)

                MasterSearchView(store: store, query: $searchQuery)
                    .tabItem { Label(SolfecraftTab.search.title, systemImage: SolfecraftTab.search.systemImage) }
                    .tag(SolfecraftTab.search)
            }
            .navigationTitle("Solfecraft")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Menu {
                        Button("Shortcut Keys") {
                            store.showShortcutGuideSheet = true
                        }
                        Button("Customize Shortcut Keys") {
                            store.selectedTab = .tools
                        }
                        Divider()
                        Button("Privacy & Security") {
                            store.showPrivacySheet = true
                        }
                        Button("Legal & Licenses") {
                            store.showLicensesSheet = true
                        }
                    } label: {
                        Label("Help", systemImage: "questionmark.circle")
                    }
                    .accessibilityLabel("Help menu")

                    Menu {
                        Button("Switch Light/Dark modes (\(store.appearanceMode.title))") {
                            store.toggleAppearanceMode()
                        }
                        Button("Shortcut Keys (\(store.shortcutBindings.count) assigned)") {
                            store.selectedTab = .tools
                        }
                    } label: {
                        Label("Settings", systemImage: "gearshape")
                    }
                    .accessibilityLabel("Settings menu")
                }
            }
            .sheet(isPresented: $store.showShortcutGuideSheet) {
                HelpShortcutKeysSheet(
                    bindings: store.shortcutBindings,
                    onCustomizeInSettings: {
                        store.selectedTab = .tools
                    }
                )
            }
            .sheet(isPresented: $store.showPrivacySheet) {
                ZeroPiiInfoSheet(
                    title: "Privacy & Security",
                    bodyText: "Solfecraft for iPhone is 100% offline and zero-PII. No accounts, no tracking, no analytics, and no personal data ever leave your device.\n\nPrivacy Policy: https://crispvanelabs.com/solfecraft/privacy\nSupport: https://crispvanelabs.com/solfecraft/support"
                )
            }
            .sheet(isPresented: $store.showLicensesSheet) {
                ZeroPiiInfoSheet(
                    title: "Legal & Licenses",
                    bodyText: "Solfecraft: Music Theory for iPhone.\nBuilt with Apple SwiftUI & Swift Standard Library with zero third-party tracking SDKs.\n\nDocumentation & Support: https://crispvanelabs.com/solfecraft/support"
                )
            }
        }
        .preferredColorScheme(store.preferredColorScheme)
    }
}

private struct PathPlaceholderView: View {
    @Environment(\.colorScheme) private var colorScheme
    var store: SolfecraftStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Welcome to Solfecraft for iPhone")
                        .font(.title3.bold())
                    Text("Feature 1 Foundation: 5-tab iPhone shell, high-contrast rounded buttons, Light/Dark mode switcher, Help → Shortcut Keys (A–Z), and Settings → Shortcut Keys customizer.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    HStack(spacing: 10) {
                        Button("Open Shortcut Keys Guide") {
                            store.showShortcutGuideSheet = true
                        }
                        .buttonStyle(SolfecraftButtonStyle())

                        Button("Open Settings") {
                            store.selectedTab = .tools
                        }
                        .buttonStyle(SolfecraftButtonStyle())
                    }
                }
                .solfecraftCard(colorScheme: colorScheme)

                if let status = store.lastStatusMessage {
                    Text(status)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 4)
                }
            }
            .padding()
        }
    }
}

private struct LessonPlaceholderView: View {
    @Environment(\.colorScheme) private var colorScheme
    var store: SolfecraftStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("Guided Lessons & Interactive Drills")
                    .font(.title3.bold())
                Text("Next feature milestone: Interactive Piano, AVAudioEngine polyphonic synthesizer, and Guided Scale Lessons.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Button("View Shortcut Keys (A–Z)") {
                    store.showShortcutGuideSheet = true
                }
                .buttonStyle(SolfecraftButtonStyle())
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .solfecraftCard(colorScheme: colorScheme)
            .padding()
        }
    }
}

private struct HarmonyPlaceholderView: View {
    @Environment(\.colorScheme) private var colorScheme
    var store: SolfecraftStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("Harmony & Ear Training")
                    .font(.title3.bold())
                Text("Scheduled milestone: Interval, Triad, 7th Chord, Cadence, and Solfege ear-training drills.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Button("Customize Shortcut Keys") {
                    store.selectedTab = .tools
                }
                .buttonStyle(SolfecraftButtonStyle())
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .solfecraftCard(colorScheme: colorScheme)
            .padding()
        }
    }
}

private struct ToolsSettingsView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Bindable var store: SolfecraftStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                ToolsMetronomeAndTunerCard(store: store)

                VStack(alignment: .leading, spacing: 10) {
                    Label("Appearance", systemImage: "circle.lefthalf.filled")
                        .font(.headline)
                    Text("Switch Light/Dark modes to verify high-contrast monochrome rounded buttons.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    HStack(spacing: 8) {
                        ForEach(AppAppearanceMode.allCases) { mode in
                            Button(mode.title) {
                                store.appearanceMode = mode
                            }
                            .buttonStyle(SolfecraftButtonStyle(compact: true))
                            .opacity(store.appearanceMode == mode ? 1.0 : 0.55)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .solfecraftCard(colorScheme: colorScheme)

                SettingsShortcutKeysSection(
                    bindings: store.shortcutBindings,
                    onSetBinding: store.setShortcutBinding,
                    onClearAll: store.clearAllShortcutBindings
                )
            }
            .padding()
        }
    }
}

private struct MasterSearchView: View {
    @Environment(\.colorScheme) private var colorScheme
    var store: SolfecraftStore
    @Binding var query: String

    private var results: [ShortcutAction] {
        ShortcutAction.alphabetical.filter { action in
            BooleanSearchEngine.matches(
                query: query,
                action: action,
                assignedCombo: store.shortcutBindings[action.id]
            )
        }
    }

    var body: some View {
        VStack(spacing: 12) {
            TextField("Boolean search (AND, OR, NOT, -term, area:lesson)", text: $query)
                .textFieldStyle(.roundedBorder)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .padding([.horizontal, .top])

            List(results) { action in
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(action.label)
                            .font(.subheadline.weight(.semibold))
                        Text("\(action.area.label) • \(action.detail)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button("Open") {
                        store.perform(action: action)
                    }
                    .buttonStyle(SolfecraftButtonStyle(compact: true))
                }
            }
            .listStyle(.plain)
        }
    }
}

private struct ZeroPiiInfoSheet: View {
    @Environment(\.dismiss) private var dismiss
    let title: String
    let bodyText: String

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                Text(bodyText)
                    .font(.body)
                Spacer()
                Button("Close") {
                    dismiss()
                }
                .buttonStyle(SolfecraftButtonStyle())
                .frame(maxWidth: .infinity)
            }
            .padding()
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
