import AVFoundation
import Foundation

/// Offline zero-dependency piano synthesizer powered by AVAudioEngine.
/// Safely handles mute state, audio-session unavailability, and simulator environments.
@MainActor
final class SolfecraftAudioEngine {
    private let engine = AVAudioEngine()
    private let playerNode = AVAudioPlayerNode()
    private let sampleRate: Double = 44_100
    private var isStarted = false
    private var sequenceTask: Task<Void, Never>?

    init() {
        engine.attach(playerNode)
        if let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1) {
            engine.connect(playerNode, to: engine.mainMixerNode, format: format)
        }
    }

    func playFrequency(_ frequencyHz: Double, durationSec: Double = 0.55, soundEnabled: Bool) {
        guard soundEnabled, frequencyHz > 20 else { return }
        ensureEngineRunning()
        guard isStarted, let buffer = synthesizePianoBuffer(frequencyHz: frequencyHz, durationSec: durationSec) else {
            return
        }
        playerNode.scheduleBuffer(buffer, at: nil, options: [], completionHandler: nil)
        if !playerNode.isPlaying {
            playerNode.play()
        }
    }

    func playSequence(_ frequenciesHz: [Double], stepDelayMs: UInt64 = 280, soundEnabled: Bool) {
        stopAll()
        guard soundEnabled, !frequenciesHz.isEmpty else { return }
        sequenceTask = Task { @MainActor [weak self] in
            for freq in frequenciesHz {
                if Task.isCancelled { break }
                self?.playFrequency(freq, durationSec: 0.45, soundEnabled: true)
                try? await Task.sleep(nanoseconds: stepDelayMs * 1_000_000)
            }
        }
    }

    func playChord(_ frequenciesHz: [Double], durationSec: Double = 0.85, soundEnabled: Bool) {
        stopAll()
        guard soundEnabled, !frequenciesHz.isEmpty else { return }
        ensureEngineRunning()
        guard isStarted, let buffer = synthesizeChordBuffer(frequenciesHz: frequenciesHz, durationSec: durationSec) else {
            return
        }
        playerNode.scheduleBuffer(buffer, at: nil, options: [], completionHandler: nil)
        if !playerNode.isPlaying {
            playerNode.play()
        }
    }

    func playMetronomeClick(accented: Bool, soundEnabled: Bool) {
        guard soundEnabled else { return }
        ensureEngineRunning()
        let freq = accented ? 1200.0 : 840.0
        guard isStarted, let buffer = synthesizeClickBuffer(frequencyHz: freq, accented: accented) else {
            return
        }
        playerNode.scheduleBuffer(buffer, at: nil, options: [], completionHandler: nil)
        if !playerNode.isPlaying {
            playerNode.play()
        }
    }

    func stopAll() {
        sequenceTask?.cancel()
        sequenceTask = nil
        if playerNode.isPlaying {
            playerNode.stop()
        }
    }

    private func ensureEngineRunning() {
        if isStarted && engine.isRunning { return }
        #if os(iOS)
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
        try? session.setActive(true)
        #endif
        do {
            try engine.start()
            isStarted = true
        } catch {
            isStarted = false
        }
    }

    private func synthesizePianoBuffer(frequencyHz: Double, durationSec: Double) -> AVAudioPCMBuffer? {
        let frameCount = AVAudioFrameCount(max(1, Int(sampleRate * durationSec)))
        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1),
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else {
            return nil
        }
        buffer.frameLength = frameCount
        guard let channelData = buffer.floatChannelData?[0] else { return nil }

        let twoPi = 2.0 * Double.pi
        for frame in 0..<Int(frameCount) {
            let t = Double(frame) / sampleRate
            let attack = min(1.0, t / 0.012)
            let decay = exp(-4.2 * t)
            let envelope = attack * decay
            // Warm piano-like harmonic blend (fundamental + 2nd + 3rd harmonics)
            let wave = 0.65 * sin(twoPi * frequencyHz * t)
                + 0.25 * sin(twoPi * frequencyHz * 2.0 * t)
                + 0.10 * sin(twoPi * frequencyHz * 3.0 * t)
            channelData[frame] = Float(0.32 * envelope * wave)
        }
        return buffer
    }

    private func synthesizeChordBuffer(frequenciesHz: [Double], durationSec: Double) -> AVAudioPCMBuffer? {
        let validFreqs = frequenciesHz.filter { $0 > 20 }
        guard !validFreqs.isEmpty else { return nil }
        let frameCount = AVAudioFrameCount(max(1, Int(sampleRate * durationSec)))
        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1),
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else {
            return nil
        }
        buffer.frameLength = frameCount
        guard let channelData = buffer.floatChannelData?[0] else { return nil }

        let twoPi = 2.0 * Double.pi
        let norm = 0.34 / Double(validFreqs.count)
        for frame in 0..<Int(frameCount) {
            let t = Double(frame) / sampleRate
            let attack = min(1.0, t / 0.015)
            let decay = exp(-3.0 * t)
            let envelope = attack * decay
            var sum = 0.0
            for freq in validFreqs {
                sum += 0.70 * sin(twoPi * freq * t) + 0.30 * sin(twoPi * freq * 2.0 * t)
            }
            channelData[frame] = Float(norm * envelope * sum)
        }
        return buffer
    }

    private func synthesizeClickBuffer(frequencyHz: Double, accented: Bool) -> AVAudioPCMBuffer? {
        let durationSec = 0.045
        let frameCount = AVAudioFrameCount(max(1, Int(sampleRate * durationSec)))
        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1),
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else {
            return nil
        }
        buffer.frameLength = frameCount
        guard let channelData = buffer.floatChannelData?[0] else { return nil }

        let twoPi = 2.0 * Double.pi
        let gain = accented ? 0.45 : 0.30
        for frame in 0..<Int(frameCount) {
            let t = Double(frame) / sampleRate
            let envelope = exp(-75.0 * t)
            let wave = sin(twoPi * frequencyHz * t)
            channelData[frame] = Float(gain * envelope * wave)
        }
        return buffer
    }
}
