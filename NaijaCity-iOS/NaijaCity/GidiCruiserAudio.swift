import AVFoundation
import Foundation

/// A lightweight, original procedural engine loop for the Gidi Cruiser.
/// It is generated locally and does not contain a third-party recording.
@MainActor
final class GidiCruiserAudio {
    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private let varispeed = AVAudioUnitVarispeed()
    private let loopBuffer: AVAudioPCMBuffer

    private(set) var isAvailable = true
    private var isDriving = false

    init() {
        let format = AVAudioFormat(
            commonFormat: .pcmFormatFloat32,
            sampleRate: 48_000,
            channels: 1,
            interleaved: false
        )!
        loopBuffer = Self.makeEngineLoop(format: format)

        engine.attach(player)
        engine.attach(varispeed)
        engine.connect(player, to: varispeed, format: format)
        engine.connect(varispeed, to: engine.mainMixerNode, format: format)
        engine.mainMixerNode.outputVolume = 0.82
    }

    func beginDriving() {
        guard isAvailable, !isDriving else { return }

        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)

            if !engine.isRunning {
                engine.prepare()
                try engine.start()
            }

            if !player.isPlaying {
                player.scheduleBuffer(loopBuffer, at: nil, options: .loops)
                player.play()
            }

            isDriving = true
            update(speedKmh: 0, throttle: false, braking: false)
        } catch {
            isAvailable = false
            isDriving = false
            player.stop()
            engine.pause()
        }
    }

    func update(speedKmh: Double, throttle: Bool, braking: Bool) {
        guard isAvailable, isDriving else { return }

        let normalizedSpeed = min(1, max(0, speedKmh / 205))
        let load: Float = throttle ? 1 : (braking ? 0.22 : 0.08)
        let rate = 0.78 + (normalizedSpeed * 1.02) + Double(load) * 0.16
        varispeed.rate = Float(min(2.0, max(0.72, rate)))
        player.volume = min(0.42, 0.15 + load * 0.20 + Float(normalizedSpeed) * 0.07)
    }

    func endDriving() {
        guard isDriving else { return }
        isDriving = false
        player.volume = 0
        player.stop()
        engine.pause()
    }

    private static func makeEngineLoop(format: AVAudioFormat) -> AVAudioPCMBuffer {
        let frameCount = AVAudioFrameCount(format.sampleRate)
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount)!
        buffer.frameLength = frameCount

        guard let samples = buffer.floatChannelData?[0] else {
            return buffer
        }

        let sampleRate = format.sampleRate
        var noiseState: UInt32 = 0xA341_316C

        for frame in 0..<Int(frameCount) {
            let time = Double(frame) / sampleRate
            let firingPulse = 0.56 + 0.44 * max(0, sin(2 * .pi * 6 * time))
            let bass = sin(2 * .pi * 46 * time) * 0.50
            let secondHarmonic = sin(2 * .pi * 92 * time + 0.24) * 0.25
            let thirdHarmonic = sin(2 * .pi * 138 * time + 0.51) * 0.14
            let fourthHarmonic = sin(2 * .pi * 184 * time + 0.72) * 0.075
            let mechanicalTone = sin(2 * .pi * 310 * time) * 0.035

            // Deterministic noise adds a restrained exhaust/mechanical texture
            // while making the one-second loop repeat consistently.
            noiseState ^= noiseState << 13
            noiseState ^= noiseState >> 17
            noiseState ^= noiseState << 5
            let noise = (Double(noiseState & 0xFFFF) / 32_767.5 - 1) * 0.025

            let engineTone = (bass + secondHarmonic + thirdHarmonic
                + fourthHarmonic + mechanicalTone) * firingPulse
            samples[frame] = Float(max(-0.82, min(0.82, engineTone + noise)))
        }

        return buffer
    }
}
