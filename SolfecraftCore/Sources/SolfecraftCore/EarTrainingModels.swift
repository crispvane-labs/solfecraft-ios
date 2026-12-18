import Foundation

public enum EarDrillMode: String, CaseIterable, Identifiable, Sendable {
    case intervals
    case triads

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .intervals: return "Intervals"
        case .triads: return "Triads"
        }
    }
}

public enum EarIntervalType: String, CaseIterable, Identifiable, Sendable {
    case minor2nd = "m2"
    case major2nd = "M2"
    case minor3rd = "m3"
    case major3rd = "M3"
    case perfect4th = "P4"
    case tritone = "TT"
    case perfect5th = "P5"
    case octave = "P8"

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .minor2nd: return "Minor 2nd"
        case .major2nd: return "Major 2nd"
        case .minor3rd: return "Minor 3rd"
        case .major3rd: return "Major 3rd"
        case .perfect4th: return "Perfect 4th"
        case .tritone: return "Tritone"
        case .perfect5th: return "Perfect 5th"
        case .octave: return "Octave"
        }
    }

    public var semitones: Int {
        switch self {
        case .minor2nd: return 1
        case .major2nd: return 2
        case .minor3rd: return 3
        case .major3rd: return 4
        case .perfect4th: return 5
        case .tritone: return 6
        case .perfect5th: return 7
        case .octave: return 12
        }
    }
}

public enum EarTriadQuality: String, CaseIterable, Identifiable, Sendable {
    case major
    case minor
    case diminished
    case augmented

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .major: return "Major Triad"
        case .minor: return "Minor Triad"
        case .diminished: return "Diminished Triad"
        case .augmented: return "Augmented Triad"
        }
    }

    public var semitoneOffsets: [Int] {
        switch self {
        case .major: return [0, 4, 7]
        case .minor: return [0, 3, 7]
        case .diminished: return [0, 3, 6]
        case .augmented: return [0, 4, 8]
        }
    }
}

public struct EarAnswerOption: Identifiable, Hashable, Sendable {
    public let id: String
    public let label: String

    public init(id: String, label: String) {
        self.id = id
        self.label = label
    }
}

public struct EarQuestion: Equatable, Sendable {
    public let mode: EarDrillMode
    public let promptTitle: String
    public let midiNotes: [Int]
    public let correctOptionId: String
    public let correctLabel: String
    public let options: [EarAnswerOption]

    public func frequenciesHz(concertA4Hz: Double = 440.0) -> [Double] {
        midiNotes.map { midi in
            concertA4Hz * pow(2.0, Double(midi - 69) / 12.0)
        }
    }
}

public enum EarTrainingGenerator {
    public static func makeQuestion(mode: EarDrillMode, seed: Int) -> EarQuestion {
        let normalizedSeed = abs(seed)
        let rootMidi = 60 + (normalizedSeed % 7) // C4..F#4 comfortable listening range
        switch mode {
        case .intervals:
            let all = EarIntervalType.allCases
            let correct = all[normalizedSeed % all.count]
            let distractors = all.filter { $0 != correct }
            var picked: [EarIntervalType] = [correct]
            for offset in 0..<3 {
                let candidate = distractors[(normalizedSeed + offset * 2) % distractors.count]
                if !picked.contains(candidate) {
                    picked.append(candidate)
                }
            }
            for fallback in distractors where picked.count < 4 {
                if !picked.contains(fallback) {
                    picked.append(fallback)
                }
            }
            let sortedOptions = picked
                .sorted { $0.semitones < $1.semitones }
                .map { EarAnswerOption(id: $0.id, label: $0.label) }
            return EarQuestion(
                mode: .intervals,
                promptTitle: "Identify the melodic interval",
                midiNotes: [rootMidi, rootMidi + correct.semitones],
                correctOptionId: correct.id,
                correctLabel: correct.label,
                options: sortedOptions
            )

        case .triads:
            let all = EarTriadQuality.allCases
            let correct = all[normalizedSeed % all.count]
            let options = all.map { EarAnswerOption(id: $0.id, label: $0.label) }
            return EarQuestion(
                mode: .triads,
                promptTitle: "Identify the triad quality",
                midiNotes: correct.semitoneOffsets.map { rootMidi + $0 },
                correctOptionId: correct.id,
                correctLabel: correct.label,
                options: options
            )
        }
    }

    public static func accuracyPercent(correct: Int, total: Int) -> Int {
        guard total > 0 else { return 0 }
        let ratio = Double(max(0, correct)) / Double(total)
        return min(100, max(0, Int((ratio * 100.0).rounded())))
    }
}
