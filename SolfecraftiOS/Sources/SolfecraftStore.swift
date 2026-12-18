import Foundation
import Observation
#if !SOLFECRAFT_XCODE_APP
import SolfecraftCore
#endif
import SwiftUI

@MainActor
@Observable
final class SolfecraftStore {
    private enum StorageKey {
        static let shortcutBindings = "solfecraft.shortcut_key_bindings_v1"
        static let appearanceMode = "solfecraft.appearance_mode_v1"
        static let soundEnabled = "solfecraft.sound_enabled_v1"
    }

    private let defaults: UserDefaults

    var selectedTab: SolfecraftTab = .path
    var appearanceMode: AppAppearanceMode {
        didSet { defaults.set(appearanceMode.rawValue, forKey: StorageKey.appearanceMode) }
    }
    var soundEnabled: Bool {
        didSet { defaults.set(soundEnabled, forKey: StorageKey.soundEnabled) }
    }
    var shortcutBindings: [String: String] {
        didSet {
            let encoded = ShortcutKeysEngine.encode(shortcutBindings)
            if encoded.isEmpty {
                defaults.removeObject(forKey: StorageKey.shortcutBindings)
            } else {
                defaults.set(encoded, forKey: StorageKey.shortcutBindings)
            }
        }
    }

    var streakDays: Int = 1
    var xpTotal: Int = 0
    var showShortcutGuideSheet: Bool = false
    var showPrivacySheet: Bool = false
    var showLicensesSheet: Bool = false
    var lastStatusMessage: String?

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let rawMode = defaults.string(forKey: StorageKey.appearanceMode)
        self.appearanceMode = rawMode.flatMap(AppAppearanceMode.init(rawValue:)) ?? .system
        if defaults.object(forKey: StorageKey.soundEnabled) == nil {
            self.soundEnabled = true
        } else {
            self.soundEnabled = defaults.bool(forKey: StorageKey.soundEnabled)
        }
        // Vanilla install / first start-up: strictly zero shortcut keys assigned.
        self.shortcutBindings = ShortcutKeysEngine.decode(defaults.string(forKey: StorageKey.shortcutBindings))
    }

    var preferredColorScheme: ColorScheme? {
        switch appearanceMode {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }

    func setShortcutBinding(actionId: String, rawCombo: String?) {
        shortcutBindings = ShortcutKeysEngine.assignBinding(
            current: shortcutBindings,
            actionId: actionId,
            rawCombo: rawCombo
        )
    }

    func clearAllShortcutBindings() {
        shortcutBindings = ShortcutKeysEngine.defaultBindings
        lastStatusMessage = "All shortcut keys cleared (vanilla default restored)."
    }

    func toggleAppearanceMode() {
        appearanceMode = appearanceMode.nextMode
    }

    @discardableResult
    func dispatchShortcutCombo(_ rawCombo: String) -> Bool {
        guard !shortcutBindings.isEmpty else { return false }
        guard let action = ShortcutKeysEngine.matchAction(bindings: shortcutBindings, combo: rawCombo) else {
            return false
        }
        perform(action: action)
        return true
    }

    func perform(action: ShortcutAction) {
        switch action.id {
        case "help_shortcut_keys":
            showShortcutGuideSheet = true
        case "sound_mute_toggle":
            soundEnabled.toggle()
            lastStatusMessage = soundEnabled ? "Audio enabled" : "Audio muted"
        default:
            selectedTab = action.targetTab
            lastStatusMessage = "Opened \(action.label)"
        }
    }
}
