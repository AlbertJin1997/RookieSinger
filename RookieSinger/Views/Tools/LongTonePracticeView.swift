import SwiftUI

/// 持续音：目标音 A4，时长环 + 音准条 + 实时秒数
struct LongTonePracticeView: View {
    private let targetNote: String = "A4"
    private let targetSeconds: Double = 15

    @State private var elapsed: Double = 0
    @State private var isRunning: Bool = false
    @State private var pitchDeviation: Double = 0   // -50..50 cents
    @State private var tick: Double = 0
    @State private var timer: Timer?

    var body: some View {
        VStack(spacing: 18) {
            // 圆环 + 目标音
            ZStack {
                Circle()
                    .fill(LinearGradient(
                        colors: [Theme.Color.primary.opacity(0.18), .clear],
                        startPoint: .top, endPoint: .bottom
                    ))
                    .frame(width: 240, height: 240)
                    .blur(radius: 18)

                Circle()
                    .stroke(Theme.Color.muted, lineWidth: 12)
                    .frame(width: 200, height: 200)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(LinearGradient(
                        colors: [Theme.Color.primary, Theme.Color.primary2],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ),
                    style: StrokeStyle(lineWidth: 12, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .frame(width: 200, height: 200)
                    .shadow(color: Theme.Color.primary.opacity(0.35), radius: 14, x: 0, y: 4)

                VStack(spacing: 4) {
                    Text(targetNote)
                        .font(.system(size: 56, weight: .black, design: .rounded))
                        .foregroundStyle(LinearGradient(
                            colors: [Theme.Color.primary, Theme.Color.primary2],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        ))
                    Text(String(format: "%.1fs / %.0fs", elapsed, targetSeconds))
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundStyle(Theme.Color.sub)
                }
            }
            .frame(height: 240)

            // 音准条
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("音准")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(Theme.Color.sub)
                    Spacer()
                    Text(deviationText)
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundStyle(deviationColor)
                }
                ZStack(alignment: .leading) {
                    // 中心线
                    GeometryReader { geo in
                        let w = geo.size.width
                        let center = w / 2
                        Capsule().fill(Theme.Color.muted)
                            .frame(height: 8)
                        // 偏差条
                        Rectangle()
                            .fill(deviationColor)
                            .frame(width: max(2, abs(CGFloat(pitchDeviation) / 50.0) * center),
                                   height: 8)
                            .offset(x: pitchDeviation >= 0 ? center : center - abs(CGFloat(pitchDeviation) / 50.0) * center)
                            .animation(.easeOut(duration: 0.15), value: pitchDeviation)
                        // 中心标线
                        Rectangle()
                            .fill(Theme.Color.text.opacity(0.4))
                            .frame(width: 1.5, height: 16)
                            .offset(x: center - 0.75)
                    }
                    .frame(height: 16)
                }
                HStack {
                    Text("-50¢")
                        .font(.system(size: 10, weight: .medium, design: .monospaced))
                        .foregroundStyle(Theme.Color.sub)
                    Spacer()
                    Text("目标")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(Theme.Color.text)
                    Spacer()
                    Text("+50¢")
                        .font(.system(size: 10, weight: .medium, design: .monospaced))
                        .foregroundStyle(Theme.Color.sub)
                }
            }
            .padding(14)
            .background(cardBg)

            // 状态文字
            HStack {
                Image(systemName: isRunning ? "waveform.circle.fill" : "pause.circle")
                    .foregroundStyle(isRunning ? Theme.Color.accent : Theme.Color.sub)
                Text(isRunning
                     ? "保持稳定的气息，让音高稳定在目标附近"
                     : "点击开始后，对着麦克风持续发出 A4 音")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Theme.Color.sub)
                    .lineLimit(2)
                Spacer()
            }
            .padding(14)
            .background(cardBg)

            bigButton(title: isRunning ? "停止" : "开始",
                      symbol: isRunning ? "stop.fill" : "play.fill",
                      action: toggle)
        }
    }

    private var progress: CGFloat {
        CGFloat(min(elapsed / targetSeconds, 1))
    }

    private var deviationText: String {
        let sign = pitchDeviation >= 0 ? "+" : ""
        return "\(sign)\(Int(pitchDeviation)) cents"
    }

    private var deviationColor: Color {
        let a = abs(pitchDeviation)
        if a < 8 { return Theme.Color.accent }
        if a < 20 { return Theme.Color.warn }
        return Theme.Color.error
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
        timer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { _ in
            elapsed = min(elapsed + 0.05, targetSeconds)
            // mock 偏差：缓慢漂移 + 随机抖动
            pitchDeviation = sin(elapsed * 1.3) * 14
                           + sin(elapsed * 4.7 + tick) * 6
                           + Double.random(in: -2...2)
            tick += 0.05
            if elapsed >= targetSeconds { stop() }
        }
    }
    private func stop() {
        isRunning = false
        timer?.invalidate()
        timer = nil
    }
}
