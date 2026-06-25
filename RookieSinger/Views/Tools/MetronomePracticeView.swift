import SwiftUI

/// 节拍器：中央 BPM 大圆 + 摆锤 + 4/4 拍点 + BPM 滑块
struct MetronomePracticeView: View {
    @State private var bpm: Double = 90
    @State private var isRunning: Bool = false
    @State private var beat: Int = 0       // 0..3
    @State private var phase: Double = 0   // 0..1，控摆锤摆动
    @State private var timer: Timer?

    var body: some View {
        VStack(spacing: 18) {
            // 中央摆锤 + BPM
            ZStack {
                Circle()
                    .fill(LinearGradient(
                        colors: [Theme.Color.primary.opacity(0.18), .clear],
                        startPoint: .top, endPoint: .bottom
                    ))
                    .frame(width: 240, height: 240)
                    .blur(radius: 18)

                Circle()
                    .stroke(Theme.Color.border, lineWidth: 10)
                    .frame(width: 200, height: 200)
                Circle()
                    .trim(from: 0, to: CGFloat(bpm) / 240.0)
                    .stroke(LinearGradient(
                        colors: [Theme.Color.primary, Theme.Color.primary2],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ),
                    style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .frame(width: 200, height: 200)

                VStack(spacing: 2) {
                    Text("\(Int(bpm))")
                        .font(.system(size: 64, weight: .black, design: .rounded))
                        .foregroundStyle(Theme.Color.text)
                    Text("BPM")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Theme.Color.sub)
                }

                // 摆锤
                Capsule()
                    .fill(LinearGradient(
                        colors: [Theme.Color.primary, Theme.Color.primary2],
                        startPoint: .top, endPoint: .bottom
                    ))
                    .frame(width: 6, height: 84)
                    .offset(y: -52)
                    .rotationEffect(.degrees(isRunning ? sin(phase * .pi * 2) * 35 : 0), anchor: .bottom)
                    .shadow(color: Theme.Color.primary.opacity(0.35), radius: 8, x: 0, y: 2)
            }
            .frame(height: 240)

            // 4/4 拍点
            HStack(spacing: 14) {
                ForEach(0..<4, id: \.self) { i in
                    Circle()
                        .fill(isRunning && i == beat ? Theme.Color.primary : Theme.Color.muted)
                        .frame(width: i == 0 ? 18 : 14,
                               height: i == 0 ? 18 : 14)
                        .overlay(
                            Circle().stroke(isRunning && i == beat
                                            ? Theme.Color.primary.opacity(0.3)
                                            : Color.clear, lineWidth: 6)
                                .scaleEffect(isRunning && i == beat ? 1.6 : 1)
                        )
                        .animation(.easeOut(duration: 0.2), value: beat)
                }
            }

            // BPM 滑块
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("速度")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Theme.Color.sub)
                    Spacer()
                    Text("\(Int(bpm)) BPM")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Theme.Color.primary)
                }
                Slider(value: $bpm, in: 40...220, step: 1)
                    .tint(Theme.Color.primary)
                    .onChange(of: bpm) { _, _ in restartIfRunning() }
            }
            .padding(14)
            .background(cardBg)

            // 拍号
            HStack(spacing: 8) {
                ForEach(["2/4", "3/4", "4/4", "6/8"], id: \.self) { sig in
                    Text(sig)
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(sig == "4/4" ? .white : Theme.Color.text)
                        .frame(maxWidth: .infinity)
                        .frame(height: 34)
                        .background(
                            Capsule().fill(sig == "4/4"
                                           ? AnyShapeStyle(LinearGradient(
                                               colors: [Theme.Color.primary, Theme.Color.primary2],
                                               startPoint: .leading, endPoint: .trailing))
                                           : AnyShapeStyle(Theme.Color.muted))
                        )
                }
            }

            // 启动/停止
            bigButton(title: isRunning ? "停止" : "开始",
                      symbol: isRunning ? "stop.fill" : "play.fill",
                      action: toggle)
        }
    }

    private var cardBg: some View {
        RoundedRectangle(cornerRadius: Theme.Radius.card - 2, style: .continuous)
            .fill(Theme.Color.card)
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Radius.card - 2, style: .continuous)
                    .stroke(Theme.Color.border, lineWidth: 0.5)
            )
    }

    private func bigButton(title: String, symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: symbol)
                    .font(.system(size: 14, weight: .bold))
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(
                LinearGradient(
                    colors: [Theme.Color.primary, Theme.Color.primary2],
                    startPoint: .leading, endPoint: .trailing
                ),
                in: RoundedRectangle(cornerRadius: Theme.Radius.btn, style: .continuous)
            )
            .shadow(color: Theme.Color.primary.opacity(0.35), radius: 16, x: 0, y: 8)
        }
        .buttonStyle(.plain)
    }

    // MARK: - 定时器
    private func toggle() {
        if isRunning { stop() } else { start() }
    }

    private func start() {
        isRunning = true
        beat = 0
        phase = 0
        let interval = 60.0 / bpm
        // 用 0.02s 粒度推进 phase 模拟摆动；按 BPM 切 beat
        timer = Timer.scheduledTimer(withTimeInterval: 0.02, repeats: true) { t in
            phase += 0.02 / interval
            if phase >= 1.0 {
                phase = 0
                beat = (beat + 1) % 4
            }
        }
    }

    private func stop() {
        isRunning = false
        timer?.invalidate()
        timer = nil
    }

    private func restartIfRunning() {
        if isRunning { start() }
    }
}
