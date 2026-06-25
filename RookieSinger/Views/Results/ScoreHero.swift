import SwiftUI

/// 结果页：分数 + 等级 + 评语（大圆环主视觉）
struct ScoreHero: View {
    let score: Int
    let grade: String
    let comment: String
    let durationText: String

    var body: some View {
        VStack(spacing: 18) {
            ZStack {
                // 外层柔光
                Circle()
                    .fill(LinearGradient(
                        colors: [Theme.Color.primary.opacity(0.30), .clear],
                        startPoint: .top,
                        endPoint: .bottom
                    ))
                    .frame(width: 220, height: 220)
                    .blur(radius: 24)
                    .allowsHitTesting(false)

                // 主圆环
                Circle()
                    .stroke(Color.white.opacity(0.10), lineWidth: 14)
                    .frame(width: 180, height: 180)
                Circle()
                    .trim(from: 0, to: CGFloat(score) / 100.0)
                    .stroke(LinearGradient(
                        colors: [Theme.Color.primary, Theme.Color.primary2],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    style: StrokeStyle(lineWidth: 14, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .frame(width: 180, height: 180)
                    .shadow(color: Theme.Color.primary.opacity(0.45),
                            radius: 18, x: 0, y: 6)

                VStack(spacing: 2) {
                    Text("\(score)")
                        .font(.system(size: 64, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                    Text(grade)
                        .font(.system(size: 22, weight: .black, design: .rounded))
                        .foregroundStyle(LinearGradient(
                            colors: [Theme.Color.primary, Theme.Color.primary2],
                            startPoint: .leading,
                            endPoint: .trailing
                        ))
                        .padding(.top, -4)
                }
            }

            VStack(spacing: 6) {
                Text(comment)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.95))
                    .multilineTextAlignment(.center)
                Text("演唱时长 \(durationText)")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white.opacity(0.55))
            }
        }
    }
}
