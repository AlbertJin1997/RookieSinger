import Foundation
import Observation
import SwiftUI
import AVFoundation

/// 跟唱页 ViewModel —— 整个 App 最复杂的 VM。
/// 持有播放状态、模式、进度、当前歌词句、定时器驱动，
/// 并把 PitchEngine 的实时数据暴露给 Canvas。
@Observable
final class SingingViewModel {
    // MARK: - 音频模式
    enum AudioMode: Equatable {
        case mock    // 用 PitchEngine 公式
        case live    // 真实麦克风
        case denied  // 权限被拒
        case error(String)  // 启动失败
    }

    // MARK: - 用户可交互状态
    var mode: SingingMode = .earphone
    var isPlaying: Bool = false
    var progress: Double = 0.0
    var phraseScore: Int = 88
    var tick: Double = 0
    var lyrics: [LyricLine] = MockDataService.lyrics
    var showModeTip: Bool = false

    // MARK: - 音频状态
    private(set) var audioMode: AudioMode = .mock
    private(set) var liveFrequency: Double? = nil
    private(set) var liveAmplitude: Double = 0
    private(set) var isLiveRunning: Bool = false

    // MARK: - 配置
    private let totalSeconds: Double = 240
    private let progressPerTick: Double = 1.0 / (240.0 * 60.0)
    private var timer: Timer?

    // MARK: - 音频采集
    private let audio: AudioCaptureService
    private let detector: PitchDetector
    /// 历史频率缓存（用于平滑 live 频率，避免曲线跳变）
    private var smoothedFrequency: Double? = nil

    // MARK: - 派生显示
    var currentTime: String { Self.format(progress * totalSeconds) }
    var totalTime: String    { Self.format(totalSeconds) }

    var progressFraction: Double { min(max(progress, 0), 1) }

    var activeLyricIndex: Int {
        guard lyrics.count > 0 else { return 0 }
        let p = progress * Double(lyrics.count)
        return min(Int(p), lyrics.count - 1)
    }

    /// 当前检测到的频率 (Hz)，如未授权 / 静音则返回 nil
    var detectedFrequency: Double? { liveFrequency }

    /// 把检测频率映射成"音准偏差 cents"（显示用）
    var liveCents: Int? {
        guard let f = liveFrequency, f > 0 else { return nil }
        return Int(1200 * log2(f / 440.0))
    }

    // MARK: - 初始化
    init(audio: AudioCaptureService = AudioCaptureService(),
         detector: PitchDetector = PitchDetector()) {
        self.audio = audio
        self.detector = detector
        bindAudio()
    }

    // MARK: - 音频生命周期
    private func bindAudio() {
        audio.onBuffer = { [weak self] samples, sr in
            guard let self else { return }
            let result = self.detector.detect(samples: samples, sampleRate: sr)
            Task { @MainActor [weak self] in
                self?.ingest(result: result)
            }
        }
    }

    private func ingest(result: PitchResult) {
        liveAmplitude = result.amplitude
        guard result.isVoiced, let f = result.frequency else {
            // 静音时缓慢衰减平滑值（保持 1.5s 尾音）
            if let s = smoothedFrequency {
                smoothedFrequency = s * 0.96
                if (smoothedFrequency ?? 0) < 50 { smoothedFrequency = nil }
                liveFrequency = smoothedFrequency
            }
            return
        }
        // EMA 平滑：避免单帧抖动
        if let s = smoothedFrequency {
            smoothedFrequency = s * 0.55 + f * 0.45
        } else {
            smoothedFrequency = f
        }
        liveFrequency = smoothedFrequency
    }

    /// 请求权限并尝试启动真实音频采集
    func startLiveAudio() async {
        let status = PermissionManager.recordStatus
        if status == .denied {
            audioMode = .denied
            return
        }
        if status == .undetermined {
            let granted = await PermissionManager.requestRecord()
            if !granted {
                audioMode = .denied
                return
            }
        }
        do {
            try audio.start()
            audioMode = .live
            isLiveRunning = true
        } catch {
            audioMode = .error(error.localizedDescription)
            isLiveRunning = false
        }
    }

    func stopLiveAudio() {
        audio.stop()
        isLiveRunning = false
        liveFrequency = nil
        smoothedFrequency = nil
    }

    // MARK: - 播放控制
    func togglePlay() {
        isPlaying.toggle()
        if isPlaying { startTimer() } else { stopTimer() }
    }

    func switchMode(to newMode: SingingMode) {
        guard newMode != mode else { return }
        mode = newMode
        showModeTip = true
    }

    func dismissTip() { showModeTip = false }

    func finish() {
        isPlaying = false
        stopTimer()
        progress = 1
    }

    func reset() {
        stopTimer()
        isPlaying = false
        progress = 0
        tick = 0
        showModeTip = false
    }

    // MARK: - 给 PitchCanvas 的数据点
    func melodyPoints(width: CGFloat, height: CGFloat) -> [CGPoint] {
        PitchEngine(width: width, height: height, tick: tick).melody()
    }

    func userPoints(width: CGFloat, height: CGFloat) -> [CGPoint] {
        let engine = PitchEngine(width: width,
                                 height: height,
                                 liveFrequency: liveFrequency,
                                 tick: tick)
        return engine.userPitch()
    }

    // MARK: - 私有
    private func startTimer() {
        stopTimer()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0 / 60.0,
                                     repeats: true) { [weak self] _ in
            guard let self else { return }
            self.tick += 1
            self.progress = min(1, self.progress + self.progressPerTick)
            if Int(self.tick) % 3 == 0 {
                self.phraseScore = self.computeLiveScore()
            }
            if self.progress >= 1 {
                self.isPlaying = false
                self.stopTimer()
            }
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func computeLiveScore() -> Int {
        let w: CGFloat = 360
        let h: CGFloat = 140
        let engine = PitchEngine(width: w, height: h,
                                 liveFrequency: liveFrequency,
                                 tick: tick)
        let melody = engine.melody()
        let user   = engine.userPitch()
        guard melody.count == user.count, melody.count > 0 else { return 88 }
        var sum: CGFloat = 0
        let step = max(melody.count / 30, 1)
        for i in Swift.stride(from: 0, to: melody.count, by: step) {
            sum += abs(melody[i].y - user[i].y)
        }
        let avg = sum / CGFloat(melody.count / step + 1)
        return max(0, min(100, 100 - Int(avg * 1.6)))
    }

    deinit {
        stopTimer()
        stopLiveAudio()
    }

    private static func format(_ sec: Double) -> String {
        let s = Int(sec)
        return String(format: "%d:%02d", s / 60, s % 60)
    }
}
