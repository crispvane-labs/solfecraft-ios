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
        static let xpTotal = "solfecraft.xp_total_v1"
        static let activeLessonId = "solfecraft.active_lesson_id_v1"
        static let earCorrect = "solfecraft.ear_correct_v1"
        static let earTotal = "solfecraft.ear_total_v1"
        static let metronomeBpm = "solfecraft.metronome_bpm_v1"
        static let metronomeTimeSig = "solfecraft.metronome_time_sig_v1"
        static let concertA4Hz = "solfecraft.concert_a4_hz_v1"
    }

    private let defaults: UserDefaults
    private let audioEngine = SolfecraftAudioEngine()
    private var metronomeTask: Task<Void, Never>?
    private var tapTimestampsSec: [Double] = []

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
    var xpTotal: Int {
        didSet { defaults.set(xpTotal, forKey: StorageKey.xpTotal) }
    }
    var activeLessonId: String {
        didSet { defaults.set(activeLessonId, forKey: StorageKey.activeLessonId) }
    }
    var lessonStepIndex: Int = 0
    var lessonFeedbackMessage: String?
    var lessonFeedbackIsError: Bool = false
    var earCorrect: Int {
        didSet { defaults.set(earCorrect, forKey: StorageKey.earCorrect) }
    }
    var earTotal: Int {
        didSet { defaults.set(earTotal, forKey: StorageKey.earTotal) }
    }
    var earDrillMode: EarDrillMode = .intervals
    var earSeed: Int = 0
    var earQuestionAnswered: Bool = false
    var earFeedbackMessage: String?
    var earFeedbackIsError: Bool = false
    var metronomeRunning: Bool = false
    var metronomeBeat: Int = 0
    var metronomeBpm: Int {
        didSet { defaults.set(metronomeBpm, forKey: StorageKey.metronomeBpm) }
    }
    var metronomeTimeSignature: MetronomeTimeSignature {
        didSet { defaults.set(metronomeTimeSignature.rawValue, forKey: StorageKey.metronomeTimeSig) }
    }
    var concertA4Hz: Int {
        didSet { defaults.set(concertA4Hz, forKey: StorageKey.concertA4Hz) }
    }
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
        self.xpTotal = defaults.integer(forKey: StorageKey.xpTotal)
        self.activeLessonId = defaults.string(forKey: StorageKey.activeLessonId) ?? GuidedScaleLesson.cMajor.id
        self.earCorrect = defaults.integer(forKey: StorageKey.earCorrect)
        self.earTotal = defaults.integer(forKey: StorageKey.earTotal)
        let savedBpm = defaults.integer(forKey: StorageKey.metronomeBpm)
        self.metronomeBpm = savedBpm == 0 ? MetronomeEngineLogic.defaultBpm : MetronomeEngineLogic.clampBpm(savedBpm)
        let rawSig = defaults.string(forKey: StorageKey.metronomeTimeSig)
        self.metronomeTimeSignature = rawSig.flatMap(MetronomeTimeSignature.init(rawValue:)) ?? .fourFour
        let savedA4 = defaults.integer(forKey: StorageKey.concertA4Hz)
        self.concertA4Hz = savedA4 == 0 ? ConcertTuningLogic.defaultA4Hz : ConcertTuningLogic.clampA4Hz(savedA4)
    }

    func setMetronomeBpm(_ bpm: Int) {
        metronomeBpm = MetronomeEngineLogic.clampBpm(bpm)
    }

    func setMetronomeTimeSignature(_ sig: MetronomeTimeSignature) {
        metronomeTimeSignature = sig
        metronomeBeat = 0
    }

    func setConcertA4Hz(_ hz: Int) {
        concertA4Hz = ConcertTuningLogic.clampA4Hz(hz)
    }

    func playConcertA4Reference() {
        audioEngine.playFrequency(Double(concertA4Hz), durationSec: 1.1, soundEnabled: soundEnabled)
    }

    func registerTapTempo() {
        let now = Date().timeIntervalSinceReferenceDate
        if let last = tapTimestampsSec.last, (now - last) > MetronomeEngineLogic.maxTapGapSeconds {
            tapTimestampsSec.removeAll()
        }
        tapTimestampsSec.append(now)
        if tapTimestampsSec.count > 6 {
            tapTimestampsSec.removeFirst(tapTimestampsSec.count - 6)
        }
        if let computed = MetronomeEngineLogic.computeTapTempoBpm(timestampsSec: tapTimestampsSec) {
            metronomeBpm = computed
        }
    }

    func toggleMetronome() {
        if metronomeRunning {
            stopMetronome()
        } else {
            startMetronome()
        }
    }

    private func startMetronome() {
        stopMetronome()
        metronomeRunning = true
        metronomeBeat = 0
        metronomeTask = Task { @MainActor [weak self] in
            while !Task.isCancelled {
                guard let self, self.metronomeRunning else { break }
                let beat = self.metronomeBeat
                self.audioEngine.playMetronomeClick(accented: beat == 0, soundEnabled: self.soundEnabled)
                let delayNs = MetronomeEngineLogic.beatIntervalNanoseconds(bpm: self.metronomeBpm)
                try? await Task.sleep(nanoseconds: delayNs)
                if Task.isCancelled || !self.metronomeRunning { break }
                let beatsCount = self.metronomeTimeSignature.beatsPerMeasure
                self.metronomeBeat = (beat + 1) % max(1, beatsCount)
            }
        }
    }

    func stopMetronome() {
        metronomeRunning = false
        metronomeTask?.cancel()
        metronomeTask = nil
        metronomeBeat = 0
    }

    var activeEarQuestion: EarQuestion {
        EarTrainingGenerator.makeQuestion(mode: earDrillMode, seed: earSeed)
    }

    var earAccuracyPercent: Int {
        EarTrainingGenerator.accuracyPercent(correct: earCorrect, total: earTotal)
    }

    func selectEarMode(_ mode: EarDrillMode) {
        earDrillMode = mode
        earQuestionAnswered = false
        earFeedbackMessage = nil
        earFeedbackIsError = false
    }

    func playCurrentEarQuestion(arpeggiated: Bool) {
        let freqs = activeEarQuestion.frequenciesHz()
        if arpeggiated {
            audioEngine.playSequence(freqs, stepDelayMs: 320, soundEnabled: soundEnabled)
        } else {
            audioEngine.playChord(freqs, durationSec: 0.9, soundEnabled: soundEnabled)
        }
    }

    func submitEarAnswer(optionId: String) {
        guard !earQuestionAnswered else { return }
        earQuestionAnswered = true
        earTotal += 1
        if optionId == activeEarQuestion.correctOptionId {
            earCorrect += 1
            xpTotal += 15
            earFeedbackIsError = false
            earFeedbackMessage = "Correct — \(activeEarQuestion.correctLabel)! +15 XP"
        } else {
            earFeedbackIsError = true
            earFeedbackMessage = "That was \(activeEarQuestion.correctLabel). Tap Next Question to continue."
        }
    }

    func nextEarQuestion() {
        earSeed += 1
        earQuestionAnswered = false
        earFeedbackMessage = nil
        earFeedbackIsError = false
    }

    var activeLesson: GuidedScaleLesson {
        GuidedScaleLesson.byId(activeLessonId)
    }

    func selectLesson(_ lessonId: String) {
        activeLessonId = GuidedScaleLesson.byId(lessonId).id
        lessonStepIndex = 0
        lessonFeedbackMessage = nil
        lessonFeedbackIsError = false
    }

    func pressPianoKey(_ key: PianoKeySpec) {
        audioEngine.playFrequency(key.frequencyHz(), soundEnabled: soundEnabled)
        let outcome = GuidedLessonEvaluator.evaluate(
            lesson: activeLesson,
            currentStepIndex: lessonStepIndex,
            pressedKeyId: key.id
        )
        lessonStepIndex = outcome.nextStepIndex
        if outcome.isCorrect {
            xpTotal += outcome.xpEarned
            lessonFeedbackIsError = false
            lessonFeedbackMessage = outcome.completedLesson
                ? "Scale completed! +\(outcome.xpEarned) XP"
                : "Correct (\(key.label))! +\(outcome.xpEarned) XP"
        } else if lessonStepIndex < activeLesson.steps.count {
            let expected = activeLesson.steps[lessonStepIndex].targetKeyId
            lessonFeedbackIsError = true
            lessonFeedbackMessage = "Played \(key.label) — try \(expected)"
        }
    }

    func auditionActiveScale() {
        let freqs = activeLesson.steps.compactMap { PianoKeySpec.byId($0.targetKeyId)?.frequencyHz() }
        audioEngine.playSequence(freqs, soundEnabled: soundEnabled)
    }

    func resetActiveLesson() {
        audioEngine.stopAll()
        lessonStepIndex = 0
        lessonFeedbackMessage = nil
        lessonFeedbackIsError = false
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
            if !soundEnabled {
                stopMetronome()
                audioEngine.stopAll()
            }
            lastStatusMessage = soundEnabled ? "Audio enabled" : "Audio muted"
        case "stop_all_audio":
            stopMetronome()
            audioEngine.stopAll()
            lastStatusMessage = "Stopped all active audio"
        case "metronome_toggle":
            toggleMetronome()
            lastStatusMessage = metronomeRunning ? "Metronome started" : "Metronome stopped"
        case "metronome_tap_tempo":
            registerTapTempo()
            lastStatusMessage = "Tap Tempo: \(metronomeBpm) BPM"
        case "concert_a4_tone":
            playConcertA4Reference()
            lastStatusMessage = "Auditioned Concert A4 (\(concertA4Hz) Hz)"
        default:
            selectedTab = action.targetTab
            lastStatusMessage = "Opened \(action.label)"
        }
    }
}
