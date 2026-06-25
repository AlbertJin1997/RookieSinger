import Foundation
import AVFoundation
import Observation

/// 实时音频采集服务 —— 基于 AVAudioEngine。
/// 启动后会把 input node 的 buffer 推给 onBuffer 回调（不在主线程）。
/// 用 @Observable 让 UI 能直接观察运行状态。
@Observable
final class AudioCaptureService {
    /// 4096 样本/帧 ≈ 92ms @ 44.1kHz
    static let bufferSize: AVAudioFrameCount = 4096

    /// 是否在运行
    private(set) var isRunning: Bool = false
    /// 错误信息
    private(set) var lastError: String?

    /// 实际采样率
    private(set) var sampleRate: Double = 44_100
    /// 实时 RMS（0..1，UI 用）
    private(set) var rms: Double = 0
    /// 最近一次 buffer 时间戳
    private(set) var lastBufferAt: Date = .distantPast

    /// 实时 buffer 回调（非主线程）
    var onBuffer: (([Float], Double) -> Void)?

    private let engine = AVAudioEngine()

    // MARK: - 生命周期
    /// 配置 + 启动引擎。需先请求麦克风权限。
    func start() throws {
        guard !isRunning else { return }

        // 配置 audio session
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playAndRecord,
                                mode: .measurement,
                                options: [.defaultToSpeaker,
                                          .allowBluetooth,
                                          .mixWithOthers])
        try session.setActive(true, options: [])

        let input = engine.inputNode
        let inputFormat = input.inputFormat(forBus: 0)
        sampleRate = inputFormat.sampleRate

        // 移除旧 tap
        input.removeTap(onBus: 0)

        // 安装 tap
        input.installTap(onBus: 0,
                         bufferSize: Self.bufferSize,
                         format: inputFormat) { [weak self] buffer, _ in
            self?.handle(buffer: buffer)
        }

        engine.prepare()
        try engine.start()
        isRunning = true
        lastError = nil
    }

    func stop() {
        guard isRunning else { return }
        engine.inputNode.removeTap(onBus: 0)
        engine.stop()
        isRunning = false
        rms = 0
    }

    // MARK: - 处理
    private func handle(buffer: AVAudioPCMBuffer) {
        guard let channelData = buffer.floatChannelData?[0] else { return }
        let frameCount = Int(buffer.frameLength)
        guard frameCount > 0 else { return }

        // 拷一份到 Swift Array（buffer 是 zero-copy，跨线程传递必须先拷贝）
        let samples = Array(UnsafeBufferPointer(start: channelData,
                                                count: frameCount))
        let sr = sampleRate

        // RMS（指数平滑）
        var sumSq: Double = 0
        for v in samples { sumSq += Double(v) * Double(v) }
        let instantRms = (sumSq / Double(frameCount)).squareRoot()

        // 推回主线程更新 UI
        Task { @MainActor [weak self] in
            guard let self else { return }
            // 指数移动平均，平滑 RMS 显示
            self.rms = self.rms * 0.6 + instantRms * 0.4
            self.lastBufferAt = Date()
        }

        // 原始 buffer 给检测器（不在主线程）
        onBuffer?(samples, sr)
    }

    deinit { stop() }
}
