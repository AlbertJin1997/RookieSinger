import Foundation
import SwiftUI

/// 模拟音高引擎。
/// 没有真实音频时，用公式生成 60fps 的原唱 + 用户音高数据。
/// MVVM：这是"领域服务"，由 SingingViewModel 驱动。
struct PitchEngine {
    let width: CGFloat
    let height: CGFloat

    /// 原唱旋律（参考线），公式与 Figma Make 的 `genMelody` 一致
    func melody(tick: Double) -> [CGPoint] {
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

    /// 用户音高（含偏差）
    func userPitch(tick: Double) -> [CGPoint] {
        let mid = height * 0.5
        var pts: [CGPoint] = []
        pts.reserveCapacity(Int(width / 3) + 1)
        var x: CGFloat = 0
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
        }
        return pts
    }

    /// 把 y 差值映射为颜色：准=青绿、偏=橙、跑=红
    static func color(forDeviation dev: CGFloat) -> Color {
        if dev < 6 { return Theme.Color.accent }
        if dev < 15 { return Theme.Color.warn }
        return Theme.Color.error
    }
}
