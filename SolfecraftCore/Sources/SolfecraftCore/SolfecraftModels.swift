import Foundation

public enum SolfecraftTab: String, CaseIterable, Identifiable, Sendable {
    case path
    case lesson
    case harmony
    case tools
    case search

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .path: return "Path"
        case .lesson: return "Lesson"
        case .harmony: return "Harmony"
        case .tools: return "Tools"
        case .search: return "Search"
        }
    }

    public var systemImage: String {
        switch self {
        case .path: return "map"
        case .lesson: return "music.note.list"
        case .harmony: return "ear"
        case .tools: return "slider.horizontal.3"
        case .search: return "magnifyingglass"
        }
    }
}

public enum AppAppearanceMode: String, CaseIterable, Identifiable, Sendable {
    case system
    case light
    case dark

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .system: return "System"
        case .light: return "Light"
        case .dark: return "Dark"
        }
    }

    public var nextMode: AppAppearanceMode {
        switch self {
        case .system: return .light
        case .light: return .dark
        case .dark: return .system
        }
    }
}

public enum ShortcutArea: String, CaseIterable, Identifiable, Sendable {
    case audio = "Audio"
    case help = "Help"
    case lesson = "Lesson"
    case navigation = "Navigation"
    case settings = "Settings"
    case tools = "Tools"

    public var id: String { rawValue }
    public var label: String { rawValue }
}

public struct ShortcutAction: Identifiable, Hashable, Sendable {
    public let id: String
    public let label: String
    public let area: ShortcutArea
    public let detail: String
    public let targetTab: SolfecraftTab

    public init(
        id: String,
        label: String,
        area: ShortcutArea,
        detail: String,
        targetTab: SolfecraftTab
    ) {
        self.id = id
        self.label = label
        self.area = area
        self.detail = detail
        self.targetTab = targetTab
    }

    public static let allActions: [ShortcutAction] = [
        ShortcutAction(id: "analysis_lab", label: "Analysis Lab", area: .lesson, detail: "Open Functional Harmony & Analysis Lab", targetTab: .lesson),
        ShortcutAction(id: "circle_of_fifths", label: "Circle of Fifths", area: .tools, detail: "Open Interactive Circle of Fifths Wheel", targetTab: .tools),
        ShortcutAction(id: "concert_a4_tone", label: "Concert A4 Reference Tone", area: .audio, detail: "Audition calibrated Concert A4 tuning pitch", targetTab: .tools),
        ShortcutAction(id: "custom_decks", label: "Custom Study Decks", area: .lesson, detail: "Open offline Custom Study Decks", targetTab: .lesson),
        ShortcutAction(id: "diatonic_chords", label: "Diatonic Triads & 7th Chords", area: .tools, detail: "Open Diatonic Triads & 7th Chords Grid", targetTab: .tools),
        ShortcutAction(id: "guided_lessons", label: "Guided Lessons", area: .lesson, detail: "Open Guided Music Theory Lessons", targetTab: .lesson),
        ShortcutAction(id: "harmony_tab", label: "Harmony Tab", area: .navigation, detail: "Switch to Harmony & Ear Training tab", targetTab: .harmony),
        ShortcutAction(id: "help_shortcut_keys", label: "Help: Shortcut Keys Guide", area: .help, detail: "Open alphabetical Shortcut Keys guide in Help menu", targetTab: .path),
        ShortcutAction(id: "key_signature_drill", label: "Key Signature Drill", area: .lesson, detail: "Launch Key Signature identification drill", targetTab: .lesson),
        ShortcutAction(id: "lesson_tab", label: "Lesson Tab", area: .navigation, detail: "Switch to Lesson tab", targetTab: .lesson),
        ShortcutAction(id: "master_search_tab", label: "Master Search Tab", area: .navigation, detail: "Switch to Master Search tab", targetTab: .search),
        ShortcutAction(id: "metronome_toggle", label: "Metronome: Start / Stop", area: .audio, detail: "Start or stop offline precision metronome", targetTab: .tools),
        ShortcutAction(id: "metronome_tap_tempo", label: "Metronome: Tap Tempo", area: .audio, detail: "Register Tap Tempo beat for metronome", targetTab: .tools),
        ShortcutAction(id: "mock_exam", label: "Mock Exam", area: .lesson, detail: "Open timed graded Music Theory Mock Exam", targetTab: .lesson),
        ShortcutAction(id: "path_tab", label: "Path Tab", area: .navigation, detail: "Switch to Path & Daily Progress tab", targetTab: .path),
        ShortcutAction(id: "rhythm_drill", label: "Rhythm Sight-Reading Drill", area: .lesson, detail: "Launch Rhythm Sight-Reading Drill", targetTab: .lesson),
        ShortcutAction(id: "satb_lab", label: "SATB Counterpoint Lab", area: .lesson, detail: "Open 4-voice SATB Counterpoint Checker", targetTab: .lesson),
        ShortcutAction(id: "settings_shortcut_keys", label: "Settings: Shortcut Keys", area: .settings, detail: "Jump to Shortcut Keys customizer in Settings", targetTab: .tools),
        ShortcutAction(id: "sound_mute_toggle", label: "Sound & Audio: Mute / Unmute", area: .audio, detail: "Toggle in-app audio synthesis on or off", targetTab: .tools),
        ShortcutAction(id: "speed_reader", label: "Speed Note Reader", area: .lesson, detail: "Launch timed Speed Note Reader sprint", targetTab: .lesson),
        ShortcutAction(id: "stop_all_audio", label: "Stop All Active Audio", area: .audio, detail: "Immediately stop active Tonic Drone and Metronome", targetTab: .tools),
        ShortcutAction(id: "tonic_drone_toggle", label: "Tonic Drone: Start / Stop", area: .audio, detail: "Start or stop functional Tonic Drone", targetTab: .tools),
        ShortcutAction(id: "tools_settings_tab", label: "Tools & Settings Tab", area: .navigation, detail: "Switch to Tools & Settings tab", targetTab: .tools),
        ShortcutAction(id: "weak_spot_review", label: "Weak Spot Review", area: .lesson, detail: "Open spaced-repetition Weak Spot Review", targetTab: .lesson),
    ]

    public static let alphabetical: [ShortcutAction] = allActions.sorted {
        $0.label.localizedCaseInsensitiveCompare($1.label) == .orderedAscending
    }

    private static let byIdMap: [String: ShortcutAction] = Dictionary(
        uniqueKeysWithValues: allActions.map { ($0.id, $0) }
    )

    public static func fromId(_ raw: String?) -> ShortcutAction? {
        guard let trimmed = raw?.trimmingCharacters(in: .whitespacesAndNewlines), !trimmed.isEmpty else {
            return nil
        }
        return byIdMap[trimmed]
    }
}

public enum ShortcutKeysEngine {
    /// Vanilla installation / first start-up default: zero shortcut keys assigned.
    public static let defaultBindings: [String: String] = [:]
    public static let unassignedLabel = "Unassigned"
    private static let maxBindingLength = 32

    private static let allowedBaseKeys: Set<String> = {
        var keys = Set<String>()
        for ascii in UInt8(ascii: "A")...UInt8(ascii: "Z") {
            keys.insert(String(UnicodeScalar(ascii)))
        }
        for digit in 0...9 {
            keys.insert("\(digit)")
        }
        for fn in 1...12 {
            keys.insert("F\(fn)")
        }
        keys.formUnion(["Space", "Esc", "Enter", "Tab", "Up", "Down", "Left", "Right"])
        return keys
    }()

    public static let quickPickPresets: [String] = [
        "Alt+1", "Alt+2", "Alt+3", "Alt+4", "Alt+5",
        "Ctrl+K", "Ctrl+M", "Ctrl+D", "Ctrl+H",
        "Esc", "Space", "M", "D", "T", "S", "F1",
    ]

    public static func normalizeCombo(_ raw: String?) -> String? {
        guard let raw else { return nil }
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed.count <= maxBindingLength else { return nil }

        let tokens = trimmed
            .split(separator: "+", omittingEmptySubsequences: false)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        guard !tokens.isEmpty, tokens.count <= 4 else { return nil }

        var ctrl = false
        var alt = false
        var shift = false
        var baseKey: String?

        for token in tokens {
            switch token.lowercased() {
            case "ctrl", "control":
                ctrl = true
            case "alt", "option", "opt":
                alt = true
            case "shift":
                shift = true
            default:
                if baseKey != nil { return nil }
                guard let normalized = normalizeBaseKey(token) else { return nil }
                baseKey = normalized
            }
        }

        guard let finalBase = baseKey else { return nil }
        var parts: [String] = []
        if ctrl { parts.append("Ctrl") }
        if alt { parts.append("Alt") }
        if shift { parts.append("Shift") }
        parts.append(finalBase)
        return parts.joined(separator: "+")
    }

    private static func normalizeBaseKey(_ raw: String) -> String? {
        let lower = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let canonical: String
        switch lower {
        case "esc", "escape": canonical = "Esc"
        case "space", "spacebar": canonical = "Space"
        case "enter", "return": canonical = "Enter"
        case "tab": canonical = "Tab"
        case "up", "arrowup": canonical = "Up"
        case "down", "arrowdown": canonical = "Down"
        case "left", "arrowleft": canonical = "Left"
        case "right", "arrowright": canonical = "Right"
        default: canonical = raw.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        }
        return allowedBaseKeys.contains(canonical) ? canonical : nil
    }

    public static func sanitizeBindings(_ raw: [String: String]) -> [String: String] {
        guard !raw.isEmpty else { return [:] }
        var clean: [String: String] = [:]
        var usedCombos = Set<String>()
        for action in ShortcutAction.alphabetical {
            guard let normalized = normalizeCombo(raw[action.id]) else { continue }
            if usedCombos.insert(normalized).inserted {
                clean[action.id] = normalized
            }
        }
        return clean
    }

    public static func assignBinding(
        current: [String: String],
        actionId: String,
        rawCombo: String?
    ) -> [String: String] {
        guard let action = ShortcutAction.fromId(actionId) else { return current }
        var next = sanitizeBindings(current)
        let trimmed = rawCombo?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if trimmed.isEmpty {
            next.removeValue(forKey: action.id)
            return next
        }
        guard let normalized = normalizeCombo(trimmed) else { return next }
        for (existingId, existingCombo) in next where existingId != action.id && existingCombo == normalized {
            next.removeValue(forKey: existingId)
        }
        next[action.id] = normalized
        return next
    }

    public static func findConflict(
        current: [String: String],
        actionId: String,
        rawCombo: String?
    ) -> ShortcutAction? {
        guard let normalized = normalizeCombo(rawCombo) else { return nil }
        guard let conflictId = current.first(where: { $0.key != actionId && $0.value == normalized })?.key else {
            return nil
        }
        return ShortcutAction.fromId(conflictId)
    }

    public static func matchAction(
        bindings: [String: String],
        combo: String?
    ) -> ShortcutAction? {
        guard !bindings.isEmpty, let normalized = normalizeCombo(combo) else { return nil }
        guard let actionId = bindings.first(where: { $0.value == normalized })?.key else { return nil }
        return ShortcutAction.fromId(actionId)
    }

    public static func encode(_ bindings: [String: String]) -> String {
        let clean = sanitizeBindings(bindings)
        guard !clean.isEmpty else { return "" }
        return ShortcutAction.alphabetical
            .compactMap { action -> String? in
                guard let combo = clean[action.id] else { return nil }
                return "\(action.id)=\(combo)"
            }
            .joined(separator: "|")
    }

    public static func decode(_ raw: String?) -> [String: String] {
        guard let raw, !raw.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return [:]
        }
        var parsed: [String: String] = [:]
        for entry in raw.split(separator: "|") {
            guard let eqIdx = entry.firstIndex(of: "=") else { continue }
            let id = String(entry[..<eqIdx]).trimmingCharacters(in: .whitespacesAndNewlines)
            let combo = String(entry[entry.index(after: eqIdx)...]).trimmingCharacters(in: .whitespacesAndNewlines)
            if ShortcutAction.fromId(id) != nil {
                parsed[id] = combo
            }
        }
        return sanitizeBindings(parsed)
    }
}

/// Core Boolean search engine supporting AND, OR, NOT, -exclusion, exact "phrases", and area:<scope>.
public enum BooleanSearchEngine {
    public static func matches(
        query: String,
        action: ShortcutAction,
        assignedCombo: String?
    ) -> Bool {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return true }

        let haystack = [
            action.label,
            action.area.label,
            action.detail,
            assignedCombo ?? ShortcutKeysEngine.unassignedLabel,
        ]
        .joined(separator: " ")
        .lowercased()

        let orGroups = splitOutsideQuotes(trimmed, delimiter: " OR ")
        return orGroups.contains { group in
            evaluateAndGroup(group, action: action, haystack: haystack)
        }
    }

    private static func evaluateAndGroup(
        _ group: String,
        action: ShortcutAction,
        haystack: String
    ) -> Bool {
        let tokens = tokenize(group)
        var negateNext = false
        for token in tokens {
            let upper = token.uppercased()
            if upper == "AND" { continue }
            if upper == "NOT" {
                negateNext = true
                continue
            }
            var isNegated = negateNext
            negateNext = false

            var term = token
            if term.hasPrefix("-"), term.count > 1 {
                isNegated = !isNegated
                term = String(term.dropFirst())
            }
            if term.hasPrefix("\""), term.hasSuffix("\""), term.count >= 2 {
                term = String(term.dropFirst().dropLast())
            }

            let termLower = term.lowercased()
            let matched: Bool
            if termLower.hasPrefix("area:") {
                let scope = String(termLower.dropFirst(5))
                matched = action.area.label.lowercased() == scope
            } else {
                matched = haystack.contains(termLower)
            }

            if isNegated ? matched : !matched {
                return false
            }
        }
        return true
    }

    private static func splitOutsideQuotes(_ input: String, delimiter: String) -> [String] {
        var result: [String] = []
        var current = ""
        var inQuotes = false
        var idx = input.startIndex
        while idx < input.endIndex {
            let ch = input[idx]
            if ch == "\"" {
                inQuotes.toggle()
                current.append(ch)
                idx = input.index(after: idx)
            } else if !inQuotes, input[idx...].uppercased().hasPrefix(delimiter) {
                result.append(current)
                current = ""
                idx = input.index(idx, offsetBy: delimiter.count)
            } else {
                current.append(ch)
                idx = input.index(after: idx)
            }
        }
        result.append(current)
        return result
    }

    private static func tokenize(_ input: String) -> [String] {
        var tokens: [String] = []
        var current = ""
        var inQuotes = false
        for ch in input {
            if ch == "\"" {
                inQuotes.toggle()
                current.append(ch)
            } else if ch.isWhitespace && !inQuotes {
                if !current.isEmpty {
                    tokens.append(current)
                    current = ""
                }
            } else {
                current.append(ch)
            }
        }
        if !current.isEmpty {
            tokens.append(current)
        }
        return tokens
    }
}
