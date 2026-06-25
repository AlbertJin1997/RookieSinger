import Foundation
import Observation
import AVFoundation

/// 工具页共享的音频控制器。
/// 一个 controller 给一个工具页用：开启后把麦克风数据喂给 PitchDetector，
/// 并把结果缓存在 main actor 上可读。
/// 与 SingingViewModel 的 audio 部分逻辑一致（共享 PitchDetector 默认参数）。
@Observable
final class ToolAudioController {
    enum Mode: Equatable {
        case idle
        case running
        case denied
        case error(String)
    }

    private(set) var mode: Mode = .idle
    private(set) var liveFrequency: Double? = nil
    private(set) var amplitude: Double = 0
    /// 最近一次发声的时间戳（用于判定"持续" / "间隔"）
    private(set) var lastVoicedAt: Date = .distantPast
    /// 平滑后的频率（EMA），用于避免曲线跳变
    private(set) var smoothedFrequency: Double? = nil

    private let audio = AudioCaptureService()
    private let detector = PitchDetector()
    private var started = false

    init() {}

    /// 请求权限并启动采集
    func start() async {
        guard !started else { return }
        started = true

        let status = PermissionManager.recordStatus
        if status == .denied {
            mode = .denied
            return
        }
        if status == .undetermined {
            let granted = await PermissionManager.requestRecord()
            if !granted {
                mode = .denied
                started = false
                return
            }
        }

        audio.onBuffer = { [weak self] samples, sr in
            guard let self else { return }
            let result = self.detector.detect(samples: samples, sampleRate: sr)
            Task { @MainActor [weak self] in self?.ingest(result: result) }
        }

        do {
            try audio.start()
            mode = .running
        } catch {
            mode = .error(error.localizedDescription)
        }
    }

    func stop() {
        audio.stop()
        mode = .idle
        started = false
        smoothedFrequency = nil
        liveFrequency = nil
        amplitude = 0
    }

    private func ingest(result: PitchResult) {
        amplitude = result.amplitude
        guard result.isVoiced, let f = result.frequency else {
            if let s = smoothedFrequency {
                smoothedFrequency = s * 0.94
                if (smoothedFrequency ?? 0) < 50 { smoothedFrequency = nil }
                liveFrequency = smoothedFrequency
            }
            return
        }
        if let s = smoothedFrequency {
            smoothedFrequency = s * 0.5 + f * 0.5
        } else {
            smoothedFrequency = f
        }
        liveFrequency = smoothedFrequency
        lastVoicedAt = Date()
    }

    /// 频率 -> MIDI
    var liveMidi: Double? {
        guard let f = liveFrequency, f > 0 else { return nil }
        return 69.0 + 12.0 * log2(f / 440.0)
    }

    /// 频率 -> centsAboveA4
    var liveCentsAboveA4: Double? {
        guard let f = liveFrequency, f > 0 else { return nil }
        return 1200.0 * log2(f / 440.0)
    }

    deinit { stop() }
}
