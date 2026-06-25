import SwiftUI

/// 紧凑版音高对比曲线（用于结果页）
struct PitchComparison: View {
    let melodyPoints: [CGPoint]
    let userPoints: [CGPoint]

    var body: some View {
        GeometryReader { geo in
            Canvas { ctx, size in
                let w = size.width
                let h = size.height
                let mid = h * 0.5

                // 网格基线
                for y in [h * 0.30, mid, h * 0.70] {
                    var p = Path()
                    p.move(to: CGPoint(x: 0, y: y))
                    p.addLine(to: CGPoint(x: w, y: y))
                    ctx.stroke(p, with: .color(Color.white.opacity(0.07)),
                               style: StrokeStyle(lineWidth: 0.5, dash: [2, 4]))
                }

                // 原唱虚线
                if melodyPoints.count > 1 {
                    var path = Path()
                    path.move(to: melodyPoints[0])
                    for p in melodyPoints.dropFirst() { path.addLine(to: p) }
                    ctx.stroke(path,
                               with: .color(.white.opacity(0.45)),
                               style: StrokeStyle(lineWidth: 1.4,
                                                  lineCap: .round,
                                                  dash: [4, 3]))
                }

                // 用户线（实线 + 渐变填充）
                if userPoints.count > 1 {
                    var linePath = Path()
                    linePath.move(to: userPoints[0])
                    for p in userPoints.dropFirst() { linePath.addLine(to: p) }

                    var fill = linePath
                    fill.addLine(to: CGPoint(x: userPoints.last!.x, y: h))
                    fill.addLine(to: CGPoint(x: userPoints.first!.x, y: h))
                    fill.closeSubpath()
                    ctx.fill(fill,
                             with: .linearGradient(
                                Gradient(colors: [
                                    Theme.Color.primary.opacity(0.45),
                                    Theme.Color.primary.opacity(0.0),
                                ]),
                                startPoint: .zero,
                                endPoint: CGPoint(x: 0, y: h)
                             ))

                    ctx.stroke(linePath,
                               with: .color(Theme.Color.primary),
                               style: StrokeStyle(lineWidth: 2.2,
                                                  lineCap: .round,
                                                  lineJoin: .round))
                }

                _ = mid
            }
            .background(
                RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                    .fill(Color.white.opacity(0.05))
            )
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
                    .stroke(Color.white.opacity(0.08), lineWidth: 0.5)
            )
        }
        .frame(height: 110)
    }
}
