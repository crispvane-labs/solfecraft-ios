import XCTest
@testable import SolfecraftCore

final class SolfecraftCoreTests: XCTestCase {

    func testVanillaDefaultHasZeroAssignedShortcutKeys() {
        XCTAssertTrue(ShortcutKeysEngine.defaultBindings.isEmpty)
        XCTAssertNil(ShortcutKeysEngine.matchAction(bindings: ShortcutKeysEngine.defaultBindings, combo: "Alt+1"))
        XCTAssertNil(ShortcutKeysEngine.matchAction(bindings: ShortcutKeysEngine.defaultBindings, combo: "Esc"))
        XCTAssertNil(ShortcutKeysEngine.matchAction(bindings: ShortcutKeysEngine.defaultBindings, combo: "Space"))
    }

    func testShortcutActionsAreStrictlyAlphabeticalAndCoverAllAreas() {
        let alpha = ShortcutAction.alphabetical
        XCTAssertEqual(alpha.count, 24)
        let labels = alpha.map { $0.label }
        let sorted = labels.sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }
        XCTAssertEqual(labels, sorted)
        XCTAssertEqual(Set(alpha.map(\.area)), Set(ShortcutArea.allCases))
    }

    func testNormalizeComboCanonicalizesAndRejectsInvalidInput() {
        XCTAssertEqual(ShortcutKeysEngine.normalizeCombo("alt+1"), "Alt+1")
        XCTAssertEqual(ShortcutKeysEngine.normalizeCombo("shift + ctrl + m"), "Ctrl+Shift+M")
        XCTAssertEqual(ShortcutKeysEngine.normalizeCombo("shift+option+control+f12"), "Ctrl+Alt+Shift+F12")
        XCTAssertEqual(ShortcutKeysEngine.normalizeCombo("escape"), "Esc")
        XCTAssertEqual(ShortcutKeysEngine.normalizeCombo("spacebar"), "Space")

        XCTAssertNil(ShortcutKeysEngine.normalizeCombo(""))
        XCTAssertNil(ShortcutKeysEngine.normalizeCombo("   "))
        XCTAssertNil(ShortcutKeysEngine.normalizeCombo("Ctrl+Alt"))
        XCTAssertNil(ShortcutKeysEngine.normalizeCombo("A+B"))
        XCTAssertNil(ShortcutKeysEngine.normalizeCombo("Ctrl+;DROP TABLE"))
        XCTAssertNil(ShortcutKeysEngine.normalizeCombo(String(repeating: "A", count: 40)))
    }

    func testAssignConflictReassignmentAndUnassign() {
        var bindings = ShortcutKeysEngine.defaultBindings
        bindings = ShortcutKeysEngine.assignBinding(current: bindings, actionId: "path_tab", rawCombo: "alt+1")
        XCTAssertEqual(bindings["path_tab"], "Alt+1")
        XCTAssertEqual(ShortcutKeysEngine.matchAction(bindings: bindings, combo: "Alt+1")?.id, "path_tab")

        let conflict = ShortcutKeysEngine.findConflict(current: bindings, actionId: "lesson_tab", rawCombo: "ALT+1")
        XCTAssertEqual(conflict?.id, "path_tab")

        bindings = ShortcutKeysEngine.assignBinding(current: bindings, actionId: "lesson_tab", rawCombo: "Alt+1")
        XCTAssertNil(bindings["path_tab"])
        XCTAssertEqual(bindings["lesson_tab"], "Alt+1")

        bindings = ShortcutKeysEngine.assignBinding(current: bindings, actionId: "lesson_tab", rawCombo: nil)
        XCTAssertTrue(bindings.isEmpty)
    }

    func testEncodeDecodeRoundTripAndMalformedResilience() {
        let raw: [String: String] = [
            "metronome_toggle": "ctrl+m",
            "stop_all_audio": "escape",
            "help_shortcut_keys": "f1",
            "unknown_id": "Alt+9",
            "path_tab": "INVALID+!!!",
        ]
        let encoded = ShortcutKeysEngine.encode(raw)
        let decoded = ShortcutKeysEngine.decode(encoded)

        XCTAssertEqual(decoded.count, 3)
        XCTAssertEqual(decoded["metronome_toggle"], "Ctrl+M")
        XCTAssertEqual(decoded["stop_all_audio"], "Esc")
        XCTAssertEqual(decoded["help_shortcut_keys"], "F1")
        XCTAssertNil(decoded["unknown_id"])
        XCTAssertNil(decoded["path_tab"])

        XCTAssertTrue(ShortcutKeysEngine.decode(nil).isEmpty)
        XCTAssertTrue(ShortcutKeysEngine.decode("").isEmpty)
        XCTAssertTrue(ShortcutKeysEngine.decode("broken|===|x=y").isEmpty)
    }

    func testBooleanSearchSupportsOperatorsAndAreaScope() {
        let metronome = ShortcutAction.fromId("metronome_toggle")!
        let pathTab = ShortcutAction.fromId("path_tab")!

        XCTAssertTrue(BooleanSearchEngine.matches(query: "area:audio AND metronome", action: metronome, assignedCombo: "Ctrl+M"))
        XCTAssertFalse(BooleanSearchEngine.matches(query: "area:audio AND NOT metronome", action: metronome, assignedCombo: "Ctrl+M"))
        XCTAssertTrue(BooleanSearchEngine.matches(query: "metronome OR path", action: pathTab, assignedCombo: nil))
        XCTAssertFalse(BooleanSearchEngine.matches(query: "tab -path", action: pathTab, assignedCombo: nil))
        XCTAssertTrue(BooleanSearchEngine.matches(query: "\"Ctrl+M\"", action: metronome, assignedCombo: "Ctrl+M"))
    }
}
