#if !SOLFECRAFT_XCODE_APP
import SolfecraftCore
#endif
import SwiftUI

struct HelpShortcutKeysSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    let bindings: [String: String]
    let onCustomizeInSettings: () -> Void

    @State private var searchQuery: String = ""
    @State private var assignedOnly: Bool = false

    private var filteredActions: [ShortcutAction] {
        ShortcutAction.alphabetical.filter { action in
            let matchesFilter = !assignedOnly || bindings[action.id] != nil
            let matchesQuery = BooleanSearchEngine.matches(
                query: searchQuery,
                action: action,
                assignedCombo: bindings[action.id]
            )
            return matchesFilter && matchesQuery
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                Text("Alphabetical reference for all \(ShortcutAction.alphabetical.count) app elements. Fresh installs start with no shortcut keys assigned.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)

                TextField("Filter (supports AND, OR, NOT, area:audio)", text: $searchQuery)
                    .textFieldStyle(.roundedBorder)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()

                HStack(spacing: 8) {
                    Button("All (\(ShortcutAction.alphabetical.count))") {
                        assignedOnly = false
                    }
                    .buttonStyle(SolfecraftButtonStyle(compact: true))
                    .opacity(assignedOnly ? 0.55 : 1.0)

                    Button("Assigned (\(bindings.count))") {
                        assignedOnly = true
                    }
                    .buttonStyle(SolfecraftButtonStyle(compact: true))
                    .opacity(assignedOnly ? 1.0 : 0.55)

                    Spacer()
                }

                if filteredActions.isEmpty {
                    ContentUnavailableView(
                        assignedOnly && bindings.isEmpty ? "No Shortcut Keys Assigned" : "No Matching Elements",
                        systemImage: "keyboard",
                        description: Text(
                            assignedOnly && bindings.isEmpty
                                ? "Vanilla installs start with zero shortcut keys. Tap Customize in Settings to assign your own."
                                : "Try a different search term or clear your filter."
                        )
                    )
                } else {
                    List(filteredActions) { action in
                        HStack(alignment: .center, spacing: 12) {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(action.label)
                                    .font(.subheadline.weight(.semibold))
                                Text("\(action.area.label) • \(action.detail)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(2)
                            }
                            Spacer(minLength: 8)
                            ShortcutComboBadge(combo: bindings[action.id], colorScheme: colorScheme)
                        }
                        .padding(.vertical, 2)
                    }
                    .listStyle(.plain)
                }

                HStack(spacing: 10) {
                    Button("Customize in Settings") {
                        dismiss()
                        onCustomizeInSettings()
                    }
                    .buttonStyle(SolfecraftButtonStyle())
                    .frame(maxWidth: .infinity)

                    Button("Close") {
                        dismiss()
                    }
                    .buttonStyle(SolfecraftButtonStyle())
                }
            }
            .padding()
            .navigationTitle("Shortcut Keys (A–Z)")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

typealias UnitAction = () -> Void

struct SettingsShortcutKeysSection: View {
    @Environment(\.colorScheme) private var colorScheme

    let bindings: [String: String]
    let onSetBinding: (String, String?) -> Void
    let onClearAll: () -> Void

    @State private var searchQuery: String = ""
    @State private var editingAction: ShortcutAction?
    @State private var showClearAllConfirmation: Bool = false

    private var filteredActions: [ShortcutAction] {
        ShortcutAction.alphabetical.filter { action in
            BooleanSearchEngine.matches(
                query: searchQuery,
                action: action,
                assignedCombo: bindings[action.id]
            )
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Shortcut Keys", systemImage: "keyboard")
                    .font(.headline)
                Spacer()
                Text("\(bindings.count) assigned")
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(Color.secondary.opacity(0.18)))
            }

            Text("Default: no shortcut keys are assigned on first start-up. Tap any element below (listed A–Z) to assign or change its shortcut key.")
                .font(.footnote)
                .foregroundStyle(.secondary)

            HStack(spacing: 8) {
                TextField("Search app elements...", text: $searchQuery)
                    .textFieldStyle(.roundedBorder)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()

                Button("Clear All") {
                    showClearAllConfirmation = true
                }
                .buttonStyle(SolfecraftButtonStyle(compact: true))
                .disabled(bindings.isEmpty)
            }

            VStack(spacing: 8) {
                ForEach(filteredActions) { action in
                    let assigned = bindings[action.id]
                    HStack(alignment: .center, spacing: 8) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(action.label)
                                .font(.subheadline.weight(.semibold))
                            Text("\(action.area.label) • \(action.detail)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(2)
                        }
                        Spacer(minLength: 6)
                        ShortcutComboBadge(combo: assigned, colorScheme: colorScheme)
                        Button(assigned == nil ? "Set" : "Change") {
                            editingAction = action
                        }
                        .buttonStyle(SolfecraftButtonStyle(compact: true))
                    }
                    .padding(10)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(colorScheme == .dark ? Color(white: 0.16) : Color.white)
                    )
                }
            }
        }
        .solfecraftCard(colorScheme: colorScheme)
        .sheet(item: $editingAction) { action in
            AssignShortcutKeySheet(
                action: action,
                currentBindings: bindings,
                onSave: { combo in
                    onSetBinding(action.id, combo)
                    editingAction = nil
                }
            )
            .presentationDetents([.medium, .large])
        }
        .alert("Clear All Shortcut Keys?", isPresented: $showClearAllConfirmation) {
            Button("Clear All", role: .destructive) {
                onClearAll()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This removes all \(bindings.count) assigned shortcut key(s) and restores the vanilla default with no shortcuts assigned.")
        }
    }
}

private struct AssignShortcutKeySheet: View {
    @Environment(\.dismiss) private var dismiss

    let action: ShortcutAction
    let currentBindings: [String: String]
    let onSave: (String?) -> Void

    @State private var rawInput: String

    init(
        action: ShortcutAction,
        currentBindings: [String: String],
        onSave: @escaping (String?) -> Void
    ) {
        self.action = action
        self.currentBindings = currentBindings
        self.onSave = onSave
        _rawInput = State(initialValue: currentBindings[action.id] ?? "")
    }

    private var normalized: String? {
        ShortcutKeysEngine.normalizeCombo(rawInput)
    }

    private var conflict: ShortcutAction? {
        ShortcutKeysEngine.findConflict(current: currentBindings, actionId: action.id, rawCombo: rawInput)
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 14) {
                Text("\(action.label) (\(action.area.label))")
                    .font(.headline)

                Text("Enter a shortcut combo (e.g. Alt+1, Ctrl+M, Space, Esc, F1) or tap a quick preset below.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)

                TextField("e.g. Alt+1, Ctrl+M, Space", text: $rawInput)
                    .textFieldStyle(.roundedBorder)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()

                Group {
                    if rawInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        Text("Leave blank or tap Unassign to keep this element unassigned.")
                            .foregroundStyle(.secondary)
                    } else if normalized == nil {
                        Text("Use A–Z, 0–9, F1–F12, Space, Esc, Enter, Tab, or Arrow keys with optional Ctrl / Alt / Shift.")
                            .foregroundStyle(.orange)
                    } else if let conflict {
                        Text("\"\(normalized!)\" is currently assigned to \(conflict.label). Saving will reassign it here.")
                            .foregroundStyle(.orange)
                    } else {
                        Text("Ready to assign: \(normalized!)")
                            .foregroundStyle(.green)
                    }
                }
                .font(.caption.weight(.medium))

                Text("QUICK PICK PRESETS")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(.secondary)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(ShortcutKeysEngine.quickPickPresets, id: \.self) { preset in
                            Button(preset) {
                                rawInput = preset
                            }
                            .buttonStyle(SolfecraftButtonStyle(compact: true))
                            .opacity(normalized == preset ? 1.0 : 0.72)
                        }
                    }
                }

                Spacer()

                HStack(spacing: 10) {
                    if currentBindings[action.id] != nil {
                        Button("Unassign") {
                            onSave(nil)
                        }
                        .buttonStyle(SolfecraftButtonStyle())
                    }

                    Button("Save") {
                        onSave(normalized)
                    }
                    .buttonStyle(SolfecraftButtonStyle())
                    .disabled(!rawInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && normalized == nil)
                    .frame(maxWidth: .infinity)

                    Button("Cancel") {
                        dismiss()
                    }
                    .buttonStyle(SolfecraftButtonStyle())
                }
            }
            .padding()
            .navigationTitle("Assign Shortcut Key")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

private struct ShortcutComboBadge: View {
    let combo: String?
    let colorScheme: ColorScheme

    var body: some View {
        let isAssigned = combo != nil
        Text(combo ?? ShortcutKeysEngine.unassignedLabel)
            .font(isAssigned ? .caption.monospaced().weight(.bold) : .caption.weight(.medium))
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(
                        isAssigned
                            ? (colorScheme == .dark ? Color.white.opacity(0.18) : Color.black.opacity(0.10))
                            : Color.secondary.opacity(0.12)
                    )
            )
            .foregroundStyle(isAssigned ? .primary : .secondary)
    }
}
