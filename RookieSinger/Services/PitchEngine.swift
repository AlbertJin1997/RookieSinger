import Foundation
import SwiftUI

/// 音高引擎。
/// - mock 模式（liveFrequency == nil）：用公式生成原唱旋律 + 用户曲线
/// - live 模式（liveFrequency != nil）：原唱仍用公式；用户曲线基于真实麦克风频率，
///   沿 x 轴做轻微的"个体颤音"扰动，让 PitchCanvas 看起来像实时跟踪
struct PitchEngine {
    let width: CGFloat
    let height: CGFloat
    /// 真实检测到的基频（Hz），用于 live 模式覆盖
    var liveFrequency: Double? = nil
    /// 给曲线加的轻微颤动相位（毫秒级，用 time*X 计算）
    var tick: Double = 0

    /// y 轴方向：1 半音 = 4pt
    private var semitoneToY: CGFloat { 4 }

    // MARK: - 原唱（虚线参考）
    /// 频率(Hz) -> y
    func y(forFrequency f: Double) -> CGFloat {
        let mid = height * 0.5
        let midi = 69.0 + 12.0 * log2(max(f, 1) / 440.0)
        // 60 (C4) 在 mid - 28 处，72 (C5) 在 mid + 28 处 => 一半音 = 4pt
        return mid - CGFloat(midi - 60) * semitoneToY
    }

    /// MIDI -> y
    func y(forMidi midi: Double) -> CGFloat {
        let mid = height * 0.5
        return mid - CGFloat(midi - 60) * semitoneToY
    }

    /// 原唱旋律（虚线参考）
    func melody() -> [CGPoint] {
        let mid = height * 0.5
        var pts: [CGPoint] = []
        pts.reserveCapacity(Int(width / 3) + 1)
        var x: CGFloat = 0
        while x <= width {
            let t = Double(x) / Double(width)
            let y = mid - sin(t * .pi) * 28 - sin(t * .pi * 3) * 9 - sin(t * 90) * 2
            pts.append(CGPoint(x: x, y: max(6, min(height - 6, CGFloat(y)))))
            x += 3
        }
        return pts
    }

    /// 用户曲线：live 模式用真实频率，mock 模式用公式
    func userPitch() -> [CGPoint] {
        if let freq = liveFrequency, freq > 0 {
            return liveUserCurve(frequency: freq)
        }
        return mockUserCurve()
    }

    // MARK: - Live 用户曲线
    /// 把一个固定频率 + 个体颤音 + 微弱漂移，铺成整条曲线
    private func liveUserCurve(frequency: Double) -> [CGPoint] {
        let centerY = y(forFrequency: frequency)
        var pts: [CGPoint] = []
        pts.reserveCapacity(Int(width / 3) + 1)
        var x: CGFloat = 0
        var i = 0
        while x <= width {
            // 个体颤音：~6Hz, ±6 cents
            let tremor = sin(Double(i) * 0.6 + tick * 4) * 0.4
            // 极小漂移：±0.6 半音
            let drift = sin(Double(i) * 0.13 + tick * 1.5) * 2.0
            let y = centerY - CGFloat(tremor + drift)
            pts.append(CGPoint(x: x, y: max(6, min(height - 6, y))))
            x += 3
            i += 1
        }
        return pts
    }

    // MARK: - Mock 用户曲线（公式）
    private func mockUserCurve() -> [CGPoint] {
        let mid = height * 0.5
        var pts: [CGPoint] = []
        pts.reserveCapacity(Int(width / 3) + 1)
        var x: CGFloat = 0
        var i = 0
        while x <= width {
            let t = Double(x) / Double(width)
            let base = mid - sin(t * .pi) * 28 - sin(t * .pi * 3) * 9
            let drift = (t > 0.28 && t < 0.46 ? -11 : 0)
                      + (t > 0.68 && t < 0.78 ? 9 : 0)
                      + sin(t * 27 + tick * 0.04) * 2.8
                      + sin(t * 90 + tick * 0.08) * 2.2
            let y = base - drift
            pts.append(CGPoint(x: x, y: max(6, min(height - 6, CGFloat(y)))))
            x += 3
            i += 1
        }
        return pts
    }

    // MARK: - 给 Results 用的紧凑版（无 live 覆盖）
    static func compactMelody(width: CGFloat, height: CGFloat) -> [CGPoint] {
        PitchEngine(width: width, height: height).melody()
    }
    static func compactUser(width: CGFloat, height: CGFloat) -> [CGPoint] {
        PitchEngine(width: width, height: height).mockUserCurve()
    }
}
