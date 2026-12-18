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

    func testPianoKeyFrequenciesAndGuidedLessonEvaluation() {
        let a4 = PianoKeySpec.byId("A4")!
        let c4 = PianoKeySpec.byId("C4")!
        let c5 = PianoKeySpec.byId("C5")!
        XCTAssertEqual(a4.frequencyHz(), 440.0, accuracy: 0.01)
        XCTAssertEqual(c4.frequencyHz(), 261.63, accuracy: 0.05)
        XCTAssertEqual(c5.frequencyHz(), 523.25, accuracy: 0.05)

        let lesson = GuidedScaleLesson.cMajor
        XCTAssertEqual(lesson.steps.count, 8)

        let wrong = GuidedLessonEvaluator.evaluate(lesson: lesson, currentStepIndex: 0, pressedKeyId: "D4")
        XCTAssertFalse(wrong.isCorrect)
        XCTAssertEqual(wrong.nextStepIndex, 0)
        XCTAssertEqual(wrong.xpEarned, 0)

        var stepIdx = 0
        var totalXp = 0
        for step in lesson.steps {
            let result = GuidedLessonEvaluator.evaluate(
                lesson: lesson,
                currentStepIndex: stepIdx,
                pressedKeyId: step.targetKeyId
            )
            XCTAssertTrue(result.isCorrect)
            stepIdx = result.nextStepIndex
            totalXp += result.xpEarned
        }
        XCTAssertEqual(stepIdx, 8)
        XCTAssertEqual(totalXp, 95) // 7 * 10 XP + 25 XP completion
    }

    func testEarTrainingQuestionGenerationAndAccuracy() {
        for seed in 0..<12 {
            let intervalQ = EarTrainingGenerator.makeQuestion(mode: .intervals, seed: seed)
            XCTAssertEqual(intervalQ.options.count, 4)
            XCTAssertEqual(Set(intervalQ.options.map(\.id)).count, 4)
            XCTAssertTrue(intervalQ.options.contains { $0.id == intervalQ.correctOptionId })
            XCTAssertEqual(intervalQ.midiNotes.count, 2)

            let triadQ = EarTrainingGenerator.makeQuestion(mode: .triads, seed: seed)
            XCTAssertEqual(triadQ.options.count, 4)
            XCTAssertTrue(triadQ.options.contains { $0.id == triadQ.correctOptionId })
            XCTAssertEqual(triadQ.midiNotes.count, 3)
        }

        XCTAssertEqual(EarTrainingGenerator.accuracyPercent(correct: 0, total: 0), 0)
        XCTAssertEqual(EarTrainingGenerator.accuracyPercent(correct: 3, total: 4), 75)
        XCTAssertEqual(EarTrainingGenerator.accuracyPercent(correct: 10, total: 10), 100)
    }

    func testMetronomeTapTempoAndConcertA4TuningBounds() {
        XCTAssertEqual(MetronomeEngineLogic.clampBpm(10), 40)
        XCTAssertEqual(MetronomeEngineLogic.clampBpm(300), 220)
        XCTAssertEqual(MetronomeEngineLogic.beatIntervalNanoseconds(bpm: 120), 500_000_000)

        // 0.5s intervals = 120 BPM
        XCTAssertEqual(MetronomeEngineLogic.computeTapTempoBpm(timestampsSec: [1.0, 1.5, 2.0, 2.5]), 120)
        // Stale gap (> 2.5s) is ignored
        XCTAssertNil(MetronomeEngineLogic.computeTapTempoBpm(timestampsSec: [1.0, 5.0]))

        XCTAssertEqual(ConcertTuningLogic.clampA4Hz(400), 415)
        XCTAssertEqual(ConcertTuningLogic.clampA4Hz(440), 440)
        XCTAssertEqual(ConcertTuningLogic.clampA4Hz(460), 444)
    }
}
