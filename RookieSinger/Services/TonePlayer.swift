import Foundation
import AVFoundation

/// 钢琴音色播放器：基于 iOS 系统 DLS（AVAudioUnitSampler），不引入额外包体。
/// 把频率转成 MIDI，sampler 用默认 GM 钢琴音色播放。
/// 如果以后想换更小的 SF2，调用 sampler.loadSoundBankInstrument(at:) 即可。
final class TonePlayer {
    private let engine = AVAudioEngine()
    private let sampler = AVAudioUnitSampler()
    private let queue = DispatchQueue(label: "TonePlayer.queue")
    private var prepared = false

    init() {
        engine.attach(sampler)
    }

    /// 顺序播放多个音。每个音播放 noteMs 后停，音与音间隔 gapMs。
    func playSequence(frequencies: [Double], noteMs: Int = 550, gapMs: Int = 80) async {
        await withCheckedContinuation { (cont: CheckedContinuation<Void, Never>) in
            queue.async { [self] in
                do {
                    try prepareIfNeeded()
                    for (idx, freq) in frequencies.enumerated() {
                        if idx > 0 {
                            Thread.sleep(forTimeInterval: Double(gapMs) / 1000.0)
                        }
                        let midi = freqToMidi(freq)
                        sampler.startNote(midi, withVelocity: 100, onChannel: 0)
                        Thread.sleep(forTimeInterval: Double(noteMs) / 1000.0)
                        sampler.stopNote(midi, onChannel: 0)
                    }
                } catch {
                    // 静默失败：训练工具页不应因音频故障崩溃
                }
                cont.resume()
            }
        }
    }

    func stop() {
        queue.async { [self] in
            for n in 0..<128 { sampler.stopNote(UInt8(n), onChannel: 0) }
        }
    }

    private func freqToMidi(_ freq: Double) -> UInt8 {
        let midi = 69.0 + 12.0 * log2(freq / 440.0)
        return UInt8(max(0, min(127, Int(midi.rounded()))))
    }

    private func prepareIfNeeded() throws {
        if prepared { return }
        let session = AVAudioSession.sharedInstance()
        // 采集服务已用 .playAndRecord 启动了 session：保持 category，只确保 active
        if session.category != .playAndRecord {
            try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try session.setActive(true, options: [])
        }
        engine.connect(sampler, to: engine.mainMixerNode, format: nil)
        engine.prepare()
        try engine.start()
        prepared = true
    }
}
