import Foundation

public enum MetronomeTimeSignature: String, CaseIterable, Identifiable, Sendable {
    case twoFour = "2/4"
    case threeFour = "3/4"
    case fourFour = "4/4"
    case sixEight = "6/8"

    public var id: String { rawValue }
    public var label: String { rawValue }

    public var beatsPerMeasure: Int {
        switch self {
        case .twoFour: return 2
        case .threeFour: return 3
        case .fourFour: return 4
        case .sixEight: return 6
        }
    }
}

public enum MetronomeEngineLogic {
    public static let minBpm = 40
    public static let maxBpm = 220
    public static let defaultBpm = 100
    public static let maxTapGapSeconds: Double = 2.5

    public static func clampBpm(_ raw: Int) -> Int {
        min(maxBpm, max(minBpm, raw))
    }

    public static func beatIntervalNanoseconds(bpm: Int) -> UInt64 {
        let clamped = Double(clampBpm(bpm))
        let seconds = 60.0 / clamped
        return UInt64((seconds * 1_000_000_000.0).rounded())
    }

    /// Computes rounded BPM from ascending tap timestamps (in seconds),
    /// ignoring any stale gaps larger than `maxTapGapSeconds`.
    public static func computeTapTempoBpm(timestampsSec: [Double]) -> Int? {
        guard timestampsSec.count >= 2 else { return nil }
        var validIntervals: [Double] = []
        for idx in 1..<timestampsSec.count {
            let delta = timestampsSec[idx] - timestampsSec[idx - 1]
            if delta > 0.12 && delta <= maxTapGapSeconds {
                validIntervals.append(delta)
            }
        }
        guard !validIntervals.isEmpty else { return nil }
        let averageSec = validIntervals.reduce(0.0, +) / Double(validIntervals.count)
        let rawBpm = Int((60.0 / averageSec).rounded())
        return clampBpm(rawBpm)
    }
}

public enum ConcertTuningLogic {
    public static let minA4Hz = 415
    public static let maxA4Hz = 444
    public static let defaultA4Hz = 440
    public static let presetsHz: [Int] = [415, 432, 440, 442, 444]

    public static func clampA4Hz(_ raw: Int) -> Int {
        min(maxA4Hz, max(minA4Hz, raw))
    }
}
