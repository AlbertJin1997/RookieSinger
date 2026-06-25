import SwiftUI

/// ⭐ 实时音高曲线画布。
/// 复刻 Figma Make 的 SVG 渲染：
///   - 横向网格线 + C5/A4/C4 参考标签
///   - 原唱参考虚线（白色 30% 透明）
///   - 用户彩色线（按偏差三色分段、圆头）
///   - 用户线下方渐变填充
///   - 播放头竖线 + 发光圆点
struct PitchCanvas: View {
    let melodyPoints: [CGPoint]
    let userPoints: [CGPoint]
    let progress: Double       // 0..1，播放头位置
    var dark: Bool = true

    var body: some View {
        Canvas { ctx, size in
            let w = size.width
            let h = size.height
            let mid = h * 0.5

            // 1) 横向网格 + 参考标签
            drawGrid(ctx: &ctx, w: w, h: h)

            // 2) 原唱虚线
            if melodyPoints.count > 1 {
                var path = Path()
                path.move(to: melodyPoints[0])
                for p in melodyPoints.dropFirst() { path.addLine(to: p) }
                let style = StrokeStyle(lineWidth: 1.6,
                                        lineCap: .round,
                                        lineJoin: .round,
                                        dash: [5, 3.5])
                ctx.stroke(path,
                           with: .color((dark ? Color.white : Theme.Color.text).opacity(0.30)),
                           style: style)
            }

            // 3) 用户线 + 渐变填充
            if userPoints.count > 1 {
                var linePath = Path()
                linePath.move(to: userPoints[0])
                for p in userPoints.dropFirst() { linePath.addLine(to: p) }

                // 3a) 填充区域
                var fill = linePath
                fill.addLine(to: CGPoint(x: userPoints.last!.x, y: h))
                fill.addLine(to: CGPoint(x: userPoints.first!.x, y: h))
                fill.closeSubpath()
                let fillGrad = Gradient(colors: [
                    Theme.Color.primary.opacity(0.55),
                    Theme.Color.primary.opacity(0.0),
                ])
                ctx.fill(fill,
                         with: .linearGradient(fillGrad,
                                               startPoint: CGPoint(x: 0, y: mid),
                                               endPoint: CGPoint(x: 0, y: h)))

                // 3b) 按段着色
                drawSegmentedLine(ctx: &ctx, w: w, melody: melodyPoints, user: userPoints)
            }

            // 4) 播放头竖线 + 发光圆点
            let headX = CGFloat(progress) * w
            var head = Path()
            head.move(to: CGPoint(x: headX, y: 0))
            head.addLine(to: CGPoint(x: headX, y: h))
            ctx.stroke(head,
                       with: .color(Theme.Color.primary.opacity(0.55)),
                       style: StrokeStyle(lineWidth: 1.2, dash: [3, 3]))

            // 发光外圈
            ctx.fill(Path(ellipseIn: CGRect(x: headX - 14, y: mid - 14, width: 28, height: 28)),
                     with: .color(Theme.Color.primary.opacity(0.25)))
            // 实心圆点
            ctx.fill(Path(ellipseIn: CGRect(x: headX - 5, y: mid - 5, width: 10, height: 10)),
                     with: .color(.white))
            ctx.fill(Path(ellipseIn: CGRect(x: headX - 2.6, y: mid - 2.6, width: 5.2, height: 5.2)),
                     with: .color(Theme.Color.primary))
        }
        .background(
            RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                .fill(dark
                      ? Color.white.opacity(0.05)
                      : Theme.Color.muted)
        )
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                .stroke(dark ? Color.white.opacity(0.08) : Theme.Color.border,
                        lineWidth: 0.5)
        )
    }

    // MARK: - 私有绘制
    private func drawGrid(ctx: inout GraphicsContext, w: CGFloat, h: CGFloat) {
        let labelColor: Color = dark ? .white.opacity(0.55) : Theme.Color.sub
        let lineColor: Color  = dark ? Color.white.opacity(0.10) : Theme.Color.border

        // 横向网格线
        for (i, label) in ["C5", "A4", "C4"].enumerated() {
            let y = h * (0.18 + Double(i) * 0.32)
            var p = Path()
            p.move(to: CGPoint(x: 0, y: y))
            p.addLine(to: CGPoint(x: w, y: y))
            ctx.stroke(p, with: .color(lineColor),
                       style: StrokeStyle(lineWidth: 0.5, dash: [2, 4]))

            // 左端文字
            let txt = Text(label)
                .font(.system(size: 9, weight: .medium, design: .rounded))
                .foregroundColor(labelColor)
            ctx.draw(txt, at: CGPoint(x: 14, y: y - 7), anchor: .topLeading)
        }
    }

    /// 把用户线按与原唱线的 y 偏差分段着色（准=青绿、偏=橙、跑=红）
    private func drawSegmentedLine(ctx: inout GraphicsContext,
                                   w: CGFloat,
                                   melody: [CGPoint],
                                   user: [CGPoint]) {
        guard melody.count == user.count, user.count > 1 else { return }
        // 用 "斜率积分差" 近似 cents —— 这里简化为逐点 y 差
        var currentColor: Color = Theme.Color.accent
        var seg = Path()
        seg.move(to: user[0])
        for i in 1..<user.count {
            let dev = abs(user[i].y - melody[i].y)
            let target: Color = dev < 6 ? Theme.Color.accent
                                   : dev < 15 ? Theme.Color.warn
                                              : Theme.Color.error
            if target != currentColor {
                // flush 上一段
                ctx.stroke(seg,
                           with: .color(currentColor),
                           style: StrokeStyle(lineWidth: 2.6,
                                              lineCap: .round,
                                              lineJoin: .round))
                seg = Path()
                seg.move(to: user[i - 1])
                seg.addLine(to: user[i])
                currentColor = target
            } else {
                seg.addLine(to: user[i])
            }
        }
        ctx.stroke(seg,
                   with: .color(currentColor),
                   style: StrokeStyle(lineWidth: 2.6,
                                      lineCap: .round,
                                      lineJoin: .round))

        // 端点小圆点
        let head = user.last!
        ctx.fill(Path(ellipseIn: CGRect(x: head.x - 3.2, y: head.y - 3.2, width: 6.4, height: 6.4)),
                 with: .color(currentColor))
        ctx.fill(Path(ellipseIn: CGRect(x: head.x - 1.6, y: head.y - 1.6, width: 3.2, height: 3.2)),
                 with: .color(.white))
    }
}
