import Foundation

public struct PianoKeySpec: Identifiable, Hashable, Sendable {
    public let id: String
    public let midi: Int
    public let label: String
    public let isSharp: Bool

    public init(id: String, midi: Int, label: String, isSharp: Bool) {
        self.id = id
        self.midi = midi
        self.label = label
        self.isSharp = isSharp
    }

    public func frequencyHz(concertA4Hz: Double = 440.0) -> Double {
        concertA4Hz * pow(2.0, Double(midi - 69) / 12.0)
    }

    public static let oneOctaveC4ToC5: [PianoKeySpec] = [
        PianoKeySpec(id: "C4", midi: 60, label: "C4", isSharp: false),
        PianoKeySpec(id: "C#4", midi: 61, label: "C#", isSharp: true),
        PianoKeySpec(id: "D4", midi: 62, label: "D4", isSharp: false),
        PianoKeySpec(id: "D#4", midi: 63, label: "D#", isSharp: true),
        PianoKeySpec(id: "E4", midi: 64, label: "E4", isSharp: false),
        PianoKeySpec(id: "F4", midi: 65, label: "F4", isSharp: false),
        PianoKeySpec(id: "F#4", midi: 66, label: "F#", isSharp: true),
        PianoKeySpec(id: "G4", midi: 67, label: "G4", isSharp: false),
        PianoKeySpec(id: "G#4", midi: 68, label: "G#", isSharp: true),
        PianoKeySpec(id: "A4", midi: 69, label: "A4", isSharp: false),
        PianoKeySpec(id: "A#4", midi: 70, label: "A#", isSharp: true),
        PianoKeySpec(id: "B4", midi: 71, label: "B4", isSharp: false),
        PianoKeySpec(id: "C5", midi: 72, label: "C5", isSharp: false),
    ]

    public static func byId(_ id: String) -> PianoKeySpec? {
        oneOctaveC4ToC5.first { $0.id == id }
    }
}

public struct GuidedLessonStep: Identifiable, Hashable, Sendable {
    public let id: Int
    public let degreeLabel: String
    public let targetKeyId: String
    public let hint: String

    public init(id: Int, degreeLabel: String, targetKeyId: String, hint: String) {
        self.id = id
        self.degreeLabel = degreeLabel
        self.targetKeyId = targetKeyId
        self.hint = hint
    }
}

public struct GuidedScaleLesson: Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let subtitle: String
    public let steps: [GuidedLessonStep]

    public init(id: String, title: String, subtitle: String, steps: [GuidedLessonStep]) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.steps = steps
    }

    public static let cMajor = GuidedScaleLesson(
        id: "unit_1_c_major",
        title: "C Major Scale",
        subtitle: "Whole–Whole–Half–Whole–Whole–Whole–Half (All natural keys)",
        steps: [
            GuidedLessonStep(id: 0, degreeLabel: "1 (Tonic)", targetKeyId: "C4", hint: "Play Middle C (C4)"),
            GuidedLessonStep(id: 1, degreeLabel: "2 (Supertonic)", targetKeyId: "D4", hint: "Whole step up to D4"),
            GuidedLessonStep(id: 2, degreeLabel: "3 (Mediant)", targetKeyId: "E4", hint: "Whole step up to E4"),
            GuidedLessonStep(id: 3, degreeLabel: "4 (Subdominant)", targetKeyId: "F4", hint: "Half step up to F4"),
            GuidedLessonStep(id: 4, degreeLabel: "5 (Dominant)", targetKeyId: "G4", hint: "Whole step up to G4"),
            GuidedLessonStep(id: 5, degreeLabel: "6 (Submediant)", targetKeyId: "A4", hint: "Whole step up to Concert A4"),
            GuidedLessonStep(id: 6, degreeLabel: "7 (Leading Tone)", targetKeyId: "B4", hint: "Whole step up to B4"),
            GuidedLessonStep(id: 7, degreeLabel: "8 (Octave)", targetKeyId: "C5", hint: "Half step up to resolve on C5"),
        ]
    )

    public static let cNaturalMinor = GuidedScaleLesson(
        id: "unit_2_c_minor",
        title: "C Natural Minor Scale",
        subtitle: "Whole–Half–Whole–Whole–Half–Whole–Whole (Eb, Ab, Bb)",
        steps: [
            GuidedLessonStep(id: 0, degreeLabel: "1 (Tonic)", targetKeyId: "C4", hint: "Play Middle C (C4)"),
            GuidedLessonStep(id: 1, degreeLabel: "2 (Supertonic)", targetKeyId: "D4", hint: "Whole step up to D4"),
            GuidedLessonStep(id: 2, degreeLabel: "b3 (Minor 3rd)", targetKeyId: "D#4", hint: "Half step up to Eb4 (D#4)"),
            GuidedLessonStep(id: 3, degreeLabel: "4 (Subdominant)", targetKeyId: "F4", hint: "Whole step up to F4"),
            GuidedLessonStep(id: 4, degreeLabel: "5 (Dominant)", targetKeyId: "G4", hint: "Whole step up to G4"),
            GuidedLessonStep(id: 5, degreeLabel: "b6 (Minor 6th)", targetKeyId: "G#4", hint: "Half step up to Ab4 (G#4)"),
            GuidedLessonStep(id: 6, degreeLabel: "b7 (Subtonic)", targetKeyId: "A#4", hint: "Whole step up to Bb4 (A#4)"),
            GuidedLessonStep(id: 7, degreeLabel: "8 (Octave)", targetKeyId: "C5", hint: "Whole step up to resolve on C5"),
        ]
    )

    public static let allLessons: [GuidedScaleLesson] = [cMajor, cNaturalMinor]

    public static func byId(_ id: String) -> GuidedScaleLesson {
        allLessons.first { $0.id == id } ?? cMajor
    }
}

public struct LessonAttemptOutcome: Equatable, Sendable {
    public let isCorrect: Bool
    public let nextStepIndex: Int
    public let completedLesson: Bool
    public let xpEarned: Int
}

public enum GuidedLessonEvaluator {
    public static func evaluate(
        lesson: GuidedScaleLesson,
        currentStepIndex: Int,
        pressedKeyId: String
    ) -> LessonAttemptOutcome {
        guard currentStepIndex >= 0, currentStepIndex < lesson.steps.count else {
            return LessonAttemptOutcome(
                isCorrect: false,
                nextStepIndex: lesson.steps.count,
                completedLesson: true,
                xpEarned: 0
            )
        }
        let target = lesson.steps[currentStepIndex].targetKeyId
        if pressedKeyId == target {
            let nextIndex = currentStepIndex + 1
            let done = nextIndex >= lesson.steps.count
            return LessonAttemptOutcome(
                isCorrect: true,
                nextStepIndex: nextIndex,
                completedLesson: done,
                xpEarned: done ? 25 : 10
            )
        } else {
            return LessonAttemptOutcome(
                isCorrect: false,
                nextStepIndex: currentStepIndex,
                completedLesson: false,
                xpEarned: 0
            )
        }
    }
}
