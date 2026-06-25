import Foundation
import Observation
import SwiftUI

/// 跟唱页 ViewModel —— 整个 App 最复杂的 VM。
/// 持有播放状态、模式、进度、当前歌词句、定时器驱动，
/// 并把 PitchEngine 的实时数据暴露给 Canvas。
@Observable
final class SingingViewModel {
    // MARK: - 用户可交互状态
    var mode: SingingMode = .earphone
    var isPlaying: Bool = false
    var progress: Double = 0.0       // 0..1
    var phraseScore: Int = 88
    var tick: Double = 0             // 给 PitchEngine 用的动画相位
    var lyrics: [LyricLine] = MockDataService.lyrics
    var showModeTip: Bool = false

    // MARK: - 配置
    private let totalSeconds: Double = 240    // 4:00 一首 demo 长度
    private let progressPerTick: Double = 1.0 / (240.0 * 60.0)
    private var timer: Timer?

    // MARK: - 派生显示
    var currentTime: String { Self.format(progress * totalSeconds) }
    var totalTime: String    { Self.format(totalSeconds) }

    var progressFraction: Double {
        min(max(progress, 0), 1)
    }

    /// 当前活跃的歌词行下标（朴素按 progress 划分）
    var activeLyricIndex: Int {
        guard lyrics.count > 0 else { return 0 }
        let p = progress * Double(lyrics.count)
        return min(Int(p), lyrics.count - 1)
    }

    /// 给 Canvas 用的原唱曲线
    func melodyPoints(width: CGFloat, height: CGFloat) -> [CGPoint] {
        PitchEngine(width: width, height: height).melody(tick: tick)
    }

    /// 给 Canvas 用的用户曲线
    func userPoints(width: CGFloat, height: CGFloat) -> [CGPoint] {
        PitchEngine(width: width, height: height).userPitch(tick: tick)
    }

    // MARK: - 行为
    func togglePlay() {
        isPlaying.toggle()
        if isPlaying {
            startTimer()
        } else {
            stopTimer()
        }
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
        // 由 RootView 监听 progress == 1 来跳转结果页，这里直接收尾。
        progress = 1
    }

    func reset() {
        stopTimer()
        isPlaying = false
        progress = 0
        tick = 0
        showModeTip = false
    }

    // MARK: - 私有
    private func startTimer() {
        stopTimer()
        timer = Timer.scheduledTimer(withTimeInterval: 1.0 / 60.0,
                                     repeats: true) { [weak self] _ in
            guard let self else { return }
            self.tick += 1
            self.progress = min(1, self.progress + self.progressPerTick)
            // 每 50ms 更新一次综合得分（用 tick % 3 近似）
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

    /// 把用户线 vs 原唱线的"整体偏移"映射成 0-100 分。
    /// 取若干采样点 x 的偏差平均，越小越接近 100。
    private func computeLiveScore() -> Int {
        let w: CGFloat = 360
        let h: CGFloat = 140
        let melody = PitchEngine(width: w, height: h).melody(tick: tick)
        let user   = PitchEngine(width: w, height: h).userPitch(tick: tick)
        guard melody.count == user.count, melody.count > 0 else { return 88 }
        var sum: CGFloat = 0
        let step = max(melody.count / 30, 1)
        for i in Swift.stride(from: 0, to: melody.count, by: step) {
            sum += abs(melody[i].y - user[i].y)
        }
        let avg = sum / CGFloat(melody.count / step + 1)
        let score = max(0, min(100, 100 - Int(avg * 1.6)))
        return score
    }

    deinit { stopTimer() }

    private static func format(_ sec: Double) -> String {
        let s = Int(sec)
        return String(format: "%d:%02d", s / 60, s % 60)
    }
}
